==========
Distribute
==========
Distributing your application in a distributable format means packaging it in a way that makes it easy to install, run
and share. A distributable format bundles everything needed (dependencies, configurations, executables) into a
convenient package.
Packaging helps making your toolkit easier to distribute and more likely to run consistently across systems.

How to distribute in Windows
----------------------------
The aim is to package the toolkit into a Windows installer (EXE file) using NSIS (Nullsoft Scriptable Install System).

Pre-requisites and setup
^^^^^^^^^^^^^^^^^^^^^^^^
1. Install chocolatey (Windows package manager)
Chocolatey lets you install tools like NSIS easily. For example, you can install NSIS by:
- Opening a PowerShell terminal as Administrator.
- Running the following command

.. code:: powershell

    Set-ExecutionPolicy Bypass -Scope Process -Force; [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072; iex ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))

Visit the `Chocolatey website <https://chocolatey.org/install>`_ for more information on the installation process.

2. Add NSIS to your PATH in Windows environment variables
Usually the NSIS is located at ``C:\Program Files (x86)\NSIS``.

3. Install NSIS using chocolatey

.. code:: powershell

    choco install nsis -y

4. Install PyInstaller
PyInstaller bundles a Python application and all its dependencies into a single package.
The user can run the packaged app without installing a Python interpreter or any modules.

This step requires the toolkit TOML file to have a section called ``freeze`` in ``[project.optional-dependencies]``.
An example can be found in `Antenna Wizard TOML file <https://github.com/ansys/pyaedt-toolkits-antenna/blob/main/pyproject.toml>`_.

Open the toolkit project in your IDE of choice, activate your virtual environment and run the following command:

.. code::

    pip install .[freeze]

5. Extract the toolkit version
This step requires you to have the `extract_version.py <https://github.com/ansys/pyaedt-toolkits-antenna/blob/main/installer/extract_version.py>`_ python script.

.. code::

    python installer/extract_version.py

6. Create the standalone executable
This step requires you to have a `frozen.spec` file. An example of such file can be found  `here <frozen_spec_>`_.
This file plays a key role in how your toolkit is turned into a standalone executable.
It defines the instructions PyInstaller uses to package your toolkit into a single executable file.

.. code::

    pyinstaller frozen.spec

7. Create a standalone installer program
This step requires you to have a `setup.nsi` file. An example of such file can be found `here <setup_nsi_>`_.
The ``setup.nsi`` file is the NSIS script (a plain text file) that describes how to build the installer, that is what files to include,
where to install them, shortcuts to create, etc., and it compiles this script into a Windows installer executable.
In simple terms ``setup.nsi`` contains instructions and by running:

.. code::

    makensis setup.nsi

NSIS turns these instructions into a standalone installer program.

How to distribute in Linux
--------------------------
On Linux, the toolkit is distributed as a single AppImage file. The AppImage bundles a relocatable
CPython and every dependency, so the end user downloads one file, makes it executable and runs it.
It does not need an installation, administrator privileges or ``libfuse2``. When FUSE is not available,
the AppImage extracts itself to a temporary directory and runs from there.

The AppImage is built inside the ``manylinux_2_28`` image, so it runs on any distribution with glibc 2.28
or later, such as Ubuntu 20.04+, Debian 11+, Red Hat Enterprise Linux and Rocky Linux 8+, Fedora and
openSUSE Leap 15.4+.

The PyAEDT Common Toolkit provides two composite GitHub actions that contain all the build logic:

- ``build-appimage`` installs the toolkit in a bundled CPython, copies the Qt system libraries that
  are not guaranteed on a desktop system, removes the dependencies that toolkits never load, checks that the
  toolkit still imports and packs the AppImage with the FUSE-free ``uruntime`` runtime.
- ``test-appimage`` runs the AppImage on a minimal distribution without FUSE and checks that the
  main window opens.

Your toolkit only needs a PNG icon and these two jobs in its workflow:

.. code:: yaml

    build-application-linux:
      name: Build Application - Linux AppImage
      runs-on: ubuntu-latest
      permissions:
        contents: read
      steps:
        - uses: actions/checkout@v7
          with:
            persist-credentials: false

        - uses: ansys/pyaedt-toolkits-common/.github/actions/build-appimage@<tag or SHA>
          with:
            app-id: antenna_toolkit
            app-name: Antenna Toolkit
            entry-module: ansys.aedt.toolkits.antenna.run_toolkit
            icon: installer/assets/antenna.png
            import-check: ansys.aedt.toolkits.antenna.ui.run_frontend skrf
            artifact-name: Antenna-Toolkit-AppImage

    test-application-linux:
      name: Test AppImage - ${{ matrix.distribution }}
      runs-on: ubuntu-latest
      needs: build-application-linux
      permissions:
        contents: read
      strategy:
        fail-fast: false
        matrix:
          distribution: [ubuntu-22.04, ubuntu-24.04, debian-12, rocky-8, rocky-9, fedora-43]
      steps:
        - uses: ansys/pyaedt-toolkits-common/.github/actions/test-appimage@<tag or SHA>
          with:
            distribution: ${{ matrix.distribution }}
            window-title: Antenna Wizard
            artifact-name: Antenna-Toolkit-AppImage

The ``build-appimage`` action accepts these inputs:

.. list-table::
   :header-rows: 1
   :widths: 25 75

   * - Input
     - Description
   * - ``app-id``
     - Lowercase application identifier. It names the desktop entry and the icon.
   * - ``app-name``
     - Display name. The AppImage is named ``<app-name with dashes>-x86_64.AppImage`` unless
       you set ``output-name``. Keep this name stable so that
       ``releases/latest/download/<file name>`` links keep working.
   * - ``entry-module``
     - Module run with ``python -m`` when the AppImage starts.
   * - ``icon``
     - PNG icon path, relative to ``project-dir``.
   * - ``install-spec``
     - Requirements to install. The default, ``.``, installs the toolkit from the checkout.
   * - ``import-check``
     - Extra modules that must import after the AppImage is pruned. The entry module and the common
       toolkit UI stack are always checked.
   * - ``keep-distributions``
     - Distributions that the pruning step must keep, for example ``tables blosc2`` if your toolkit
       uses HDF5 files.
   * - ``python-version``
     - CPython version to bundle. The default, ``3.13``, matches the default Python version of PyAEDT
       and uses the latest patch release. Set a full version, such as ``3.13.17``, to pin the patch.
   * - ``artifact-name``
     - Name of the uploaded workflow artifact. Leave it empty to skip the upload.

To build the AppImage locally, run the build script from the toolkit repository root inside the
``manylinux_2_28`` image:

.. code:: bash

    docker run --rm -v "$PWD:/src" -w /src \
        -v /path/to/pyaedt-toolkits-common/.github/actions/build-appimage:/appimage:ro \
        -e APP_ID=antenna_toolkit -e APP_NAME="Antenna Toolkit" \
        -e ENTRY_MODULE=ansys.aedt.toolkits.antenna.run_toolkit \
        -e ICON=installer/assets/antenna.png -e APPIMAGE_EXTRACT_AND_RUN=1 \
        quay.io/pypa/manylinux_2_28_x86_64 bash /appimage/build_appimage.sh

.. _frozen_spec: https://github.com/ansys/pyaedt-toolkits-antenna/blob/main/frozen.spec
.. _setup_nsi: https://github.com/ansys/pyaedt-toolkits-antenna/blob/main/setup.nsi