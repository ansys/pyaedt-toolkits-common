#!/usr/bin/env bash
# Build a portable AppImage for a PyAEDT toolkit.
#
# The AppImage bundles a relocatable CPython (python-appimage, manylinux_2_28)
# and uses the static uruntime AppImage runtime. uruntime ships its own
# squashfuse, so libfuse2 is not required on the target system. When FUSE is
# unavailable it falls back to user namespaces and then to extract-and-run.
# prune_appdir.sh drops the dependencies that toolkits never load.
#
# Run it inside the quay.io/pypa/manylinux_2_28_x86_64 image so that every
# bundled library works on glibc 2.28 and later (RHEL/Rocky 8, Ubuntu 20.04+,
# Debian 11+, openSUSE Leap 15.4+). The build-appimage action does this for
# you. To build locally, from the toolkit repository root:
#
#   docker run --rm -v "$PWD:/src" -w /src \
#       -v /path/to/pyaedt-toolkits-common/.github/actions/build-appimage:/appimage:ro \
#       -e APP_ID=antenna_toolkit -e APP_NAME="Antenna Toolkit" \
#       -e ENTRY_MODULE=ansys.aedt.toolkits.antenna.run_toolkit \
#       -e ICON=installer/assets/antenna.png \
#       quay.io/pypa/manylinux_2_28_x86_64 bash /appimage/build_appimage.sh
#
# Configuration (environment variables):
#   APP_ID            Required. Lowercase identifier, for example antenna_toolkit.
#   APP_NAME          Required. Display name, for example "Antenna Toolkit".
#   ENTRY_MODULE      Required. Module run with "python -m" when the AppImage starts.
#   ICON              Required. PNG icon, relative to PROJECT_DIR.
#   APP_COMMENT       Desktop entry comment. Defaults to "Ansys AEDT ${APP_NAME}".
#   PROJECT_DIR       Toolkit repository root. Defaults to the current directory.
#   INSTALL_SPEC      Space-separated pip requirements, relative to PROJECT_DIR. Defaults to ".".
#   OUTPUT_DIR        Output directory, relative to PROJECT_DIR. Defaults to "dist".
#   OUTPUT_NAME       AppImage file name. Defaults to "<APP_NAME with dashes>-x86_64.AppImage".
#   IMPORT_CHECK      Extra modules (whitespace separated) that must import after pruning.
#   KEEP_DISTRIBUTIONS Distributions (whitespace separated) that prune_appdir.sh must keep.
#   PYTHON_VERSION    CPython version to bundle, either minor (3.13) to use the latest
#                     patch published by python-appimage, or full (3.13.17). Defaults to 3.13.
#   HOST_UID/HOST_GID Owner of the generated files. Defaults to root.
set -euo pipefail

if ! command -v dnf >/dev/null || ! command -v patchelf >/dev/null; then
    echo "Run this script inside the quay.io/pypa/manylinux_2_28_x86_64 image." >&2
    exit 1
fi

: "${APP_ID:?APP_ID is required}"
: "${APP_NAME:?APP_NAME is required}"
: "${ENTRY_MODULE:?ENTRY_MODULE is required}"
: "${ICON:?ICON is required}"
APP_COMMENT="${APP_COMMENT:-Ansys AEDT ${APP_NAME}}"
INSTALL_SPEC="${INSTALL_SPEC:-.}"
IMPORT_CHECK="${IMPORT_CHECK:-}"
export KEEP_DISTRIBUTIONS="${KEEP_DISTRIBUTIONS:-}"

PYTHON_FULL_VERSION="${PYTHON_VERSION:-3.13}"
PYTHON_VERSION="$(echo "${PYTHON_FULL_VERSION}" | cut -d. -f1,2)"
PYTHON_TAG="cp${PYTHON_VERSION/./}-cp${PYTHON_VERSION/./}"
PLATFORM_TAG="manylinux_2_28"
URUNTIME_VERSION="${URUNTIME_VERSION:-v0.8.5}"

# python-appimage only keeps the latest patch of each minor version, so resolve it.
if [ "${PYTHON_FULL_VERSION}" = "${PYTHON_VERSION}" ]; then
    PYTHON_FULL_VERSION="$(
        curl --fail --location --retry 3 --silent --show-error \
            ${GITHUB_TOKEN:+--header "Authorization: Bearer ${GITHUB_TOKEN}"} \
            "https://api.github.com/repos/niess/python-appimage/releases/tags/python${PYTHON_VERSION}" \
            | grep -o "python${PYTHON_VERSION}\.[0-9]*-${PYTHON_TAG}-${PLATFORM_TAG}_x86_64\.AppImage" \
            | head -n 1 | sed "s/^python\([0-9.]*\)-.*/\1/"
    )"
    if [ -z "${PYTHON_FULL_VERSION}" ]; then
        echo "No python-appimage build found for Python ${PYTHON_VERSION} and ${PLATFORM_TAG}." >&2
        exit 1
    fi
fi
echo "Bundling Python ${PYTHON_FULL_VERSION}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "${PROJECT_DIR:-.}" && pwd)"
cd "${PROJECT_DIR}"
OUTPUT_DIR="${OUTPUT_DIR:-dist}"
mkdir -p "${OUTPUT_DIR}"
OUTPUT_DIR="$(cd "${OUTPUT_DIR}" && pwd)"
# Fixed file name so releases/latest/download/<name> stays stable across versions.
OUTPUT_NAME="${OUTPUT_NAME:-${APP_NAME// /-}-x86_64.AppImage}"
OUTPUT="${OUTPUT_DIR}/${OUTPUT_NAME}"
ICON="$(readlink -f "${ICON}")"
[ -f "${ICON}" ] || { echo "Icon not found: ${ICON}" >&2; exit 1; }

# Requirements that point to an existing path are installed from that path.
INSTALL_ARGS=()
for spec in ${INSTALL_SPEC}; do
    if [ -e "${spec%%\[*}" ]; then
        INSTALL_ARGS+=("$(readlink -f "${spec%%\[*}")${spec#"${spec%%\[*}"}")
    else
        INSTALL_ARGS+=("${spec}")
    fi
done

WORK_DIR="${WORK_DIR:-$(mktemp -d)}"
APPDIR="${WORK_DIR}/AppDir"

PYTHON_APPIMAGE_URL="https://github.com/niess/python-appimage/releases/download/python${PYTHON_VERSION}/python${PYTHON_FULL_VERSION}-${PYTHON_TAG}-${PLATFORM_TAG}_x86_64.AppImage"
URUNTIME_URL="https://github.com/VHSgunzo/uruntime/releases/download/${URUNTIME_VERSION}/uruntime-appimage-squashfs-x86_64"

download() {
    curl --fail --location --retry 3 --silent --show-error "$1" --output "$2"
}

echo "Building ${OUTPUT_NAME} in ${WORK_DIR}"
cd "${WORK_DIR}"

[ -f python.AppImage ] || download "${PYTHON_APPIMAGE_URL}" python.AppImage
[ -f uruntime ] || download "${URUNTIME_URL}" uruntime
chmod +x python.AppImage uruntime

rm -rf squashfs-root "${APPDIR}"
./python.AppImage --appimage-extract >/dev/null
mv squashfs-root "${APPDIR}"
PYTHON_HOME="${APPDIR}/opt/python${PYTHON_VERSION}"
PYTHON="${PYTHON_HOME}/bin/python${PYTHON_VERSION}"

# Resolve wheels for the oldest supported glibc, not for the build host.
"${PYTHON}" -m pip install --quiet --upgrade uv
"${PYTHON}" -m uv pip install \
    --python "${PYTHON}" \
    --python-platform "x86_64-${PLATFORM_TAG}" \
    --link-mode copy \
    --compile-bytecode \
    "${INSTALL_ARGS[@]}"
"${PYTHON}" -m uv pip uninstall --python "${PYTHON}" uv pip >/dev/null 2>&1 || true

# Console scripts installed by pip have an absolute shebang from the build host.
find "${PYTHON_HOME}/bin" -mindepth 1 ! -name 'python*' -delete

bash "${SCRIPT_DIR}/bundle_libs.sh" "${APPDIR}" "${PYTHON_VERSION}"
bash "${SCRIPT_DIR}/prune_appdir.sh" "${APPDIR}" "${PYTHON_VERSION}"

# Fail early if pruning removed something the toolkit imports.
QT_QPA_PLATFORM=offscreen "${PYTHON}" - "${ENTRY_MODULE}" ${IMPORT_CHECK} <<'EOF'
import importlib
import sys

modules = [
    "ansys.aedt.toolkits.common.backend.api",
    "ansys.aedt.toolkits.common.backend.rest_api",
    "ansys.aedt.toolkits.common.ui.main_window.main_window_layout",
    "ansys.tools.visualization_interface",
    "ansys.tools.visualization_interface.backends.pyvista",
    "matplotlib.pyplot",
    "pyqtgraph",
    "pyvistaqt",
    "qdarkstyle",
    "PySide6.QtOpenGLWidgets",
    "PySide6.QtSvgWidgets",
    *sys.argv[1:],
]
for name in modules:
    importlib.import_module(name)
print(f"Import check passed for {len(modules)} modules")
EOF

sed "s/\r$//; s/@PYTHON_VERSION@/${PYTHON_VERSION}/g; s/@ENTRY_MODULE@/${ENTRY_MODULE}/g; s/@APP_NAME@/${APP_NAME}/g" \
    "${SCRIPT_DIR}/AppRun" > "${APPDIR}/AppRun"
chmod +x "${APPDIR}/AppRun"

rm -f "${APPDIR}"/*.desktop "${APPDIR}"/*.png "${APPDIR}"/.DirIcon
rm -rf "${APPDIR}"/usr/share/applications "${APPDIR}"/usr/share/icons "${APPDIR}"/usr/share/metainfo
cat > "${APPDIR}/${APP_ID}.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=${APP_NAME}
Comment=${APP_COMMENT}
Exec=AppRun
Icon=${APP_ID}
Terminal=false
Categories=Science;Engineering;
StartupWMClass=${APP_ID}
EOF
install -Dm644 "${APPDIR}/${APP_ID}.desktop" "${APPDIR}/usr/share/applications/${APP_ID}.desktop"
install -Dm644 "${ICON}" "${APPDIR}/usr/share/icons/hicolor/256x256/apps/${APP_ID}.png"
cp "${ICON}" "${APPDIR}/${APP_ID}.png"
ln -sf "${APP_ID}.png" "${APPDIR}/.DirIcon"

# Large images must still start without FUSE, so always allow extraction.
sed -i 's|URUNTIME_EXTRACT=[0-9]|URUNTIME_EXTRACT=2|' uruntime

rm -f image.squashfs
./uruntime --appimage-mksquashfs "${APPDIR}" image.squashfs \
    -root-owned -noappend -comp zstd -Xcompression-level 19 -b 1M -quiet
cat uruntime image.squashfs > "${OUTPUT}"
chmod +x "${OUTPUT}"

if [ -n "${HOST_UID:-}" ]; then
    chown -R "${HOST_UID}:${HOST_GID:-${HOST_UID}}" "${OUTPUT_DIR}"
fi

echo "Created ${OUTPUT} ($(du -h "${OUTPUT}" | cut -f1))"
