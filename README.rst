.. image:: https://raw.githubusercontent.com/ansys/pyaedt-toolkits-common/main/doc/source/_static/banner.svg
   :alt: PyAEDT Common Toolkit: build consistent AEDT applications with reusable backend, UI, and REST API components.
   :width: 100%

PyAEDT Common Toolkit
=====================

|pyansys| |pypi| |PyPIact| |PythonVersion| |Nightly| |coverage| |MIT|  |black|

.. |pyansys| image:: https://img.shields.io/badge/Py-Ansys-ffc107.svg?logo=data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAIAAACQkWg2AAABDklEQVQ4jWNgoDfg5mD8vE7q/3bpVyskbW0sMRUwofHD7Dh5OBkZGBgW7/3W2tZpa2tLQEOyOzeEsfumlK2tbVpaGj4N6jIs1lpsDAwMJ278sveMY2BgCA0NFRISwqkhyQ1q/Nyd3zg4OBgYGNjZ2ePi4rB5loGBhZnhxTLJ/9ulv26Q4uVk1NXV/f///////69du4Zdg78lx//t0v+3S88rFISInD59GqIH2esIJ8G9O2/XVwhjzpw5EAam1xkkBJn/bJX+v1365hxxuCAfH9+3b9/+////48cPuNehNsS7cDEzMTAwMMzb+Q2u4dOnT2vWrMHu9ZtzxP9vl/69RVpCkBlZ3N7enoDXBwEAAA+YYitOilMVAAAAAElFTkSuQmCC
   :target: https://docs.pyansys.com/
   :alt: PyAnsys

.. |pypi| image:: https://img.shields.io/pypi/v/ansys-aedt-toolkits-common.svg?logo=python&logoColor=white
   :target: https://pypi.org/project/ansys-aedt-toolkits-common/

.. |PyPIact| image:: https://static.pepy.tech/badge/ansys-aedt-toolkits-common/month
   :target: https://www.pepy.tech/projects/ansys-aedt-toolkits-common

.. |PythonVersion| image:: https://img.shields.io/badge/python-3.12+-blue.svg
   :target: https://www.python.org/downloads/

.. |Nightly| image:: https://github.com/ansys/pyaedt-toolkits-common/actions/workflows/nightly-test.yml/badge.svg
   :target: https://github.com/ansys/pyaedt-toolkits-common/actions/workflows/nightly-test.yml

.. |coverage| image:: https://codecov.io/gh/ansys/pyaedt-toolkits-common/branch/main/graph/badge.svg
   :target: https://codecov.io/gh/ansys/pyaedt-toolkits-common

.. |MIT| image:: https://img.shields.io/badge/License-MIT-yellow.svg
   :target: https://opensource.org/licenses/MIT

.. |black| image:: https://img.shields.io/badge/code%20style-black-000000.svg?style=flat
   :target: https://github.com/psf/black
   :alt: black

.. reuse_start

The **PyAEDT Common Toolkit** provides reusable backend, user-interface, and REST API
components for building consistent `Ansys Electronics Desktop
<https://www.ansys.com/products/electronics>`_ (AEDT) toolkits. Use it to
connect to AEDT, expose toolkit operations, build desktop interfaces, and
standardize common workflows across applications. It requires AEDT 2023 R2 or
later and also supports the AEDT Student Version for 2023 R2 or later.

.. list-table::
   :widths: 50 50

   * - .. image:: https://raw.githubusercontent.com/ansys/pyaedt-toolkits-common/main/doc/source/_static/toolkit_architecture.png
          :alt: Common toolkit architecture showing the backend, REST API, and user interface

       **Connect the backend and UI**
     - .. image:: https://raw.githubusercontent.com/ansys/pyaedt-toolkits-common/main/doc/source/_static/user_interface.png
          :alt: Common toolkit desktop user interface layout

       **Build consistent desktop applications**
   * - .. image:: https://raw.githubusercontent.com/ansys/pyaedt-toolkits-common/main/doc/source/_static/rest_methods.png
          :alt: REST API methods for a common toolkit

       **Expose a REST API**
     - .. image:: https://raw.githubusercontent.com/ansys/pyaedt-toolkits-common/main/doc/source/_static/console.png
          :alt: PyAEDT console connected to an AEDT session

       **Automate AEDT from Python**

Get started
~~~~~~~~~~~

Install from PyPI
-----------------

Install the backend methods with `uv <https://docs.astral.sh/uv/>`_ or ``pip``:

.. code:: bash

   uv pip install ansys-aedt-toolkits-common

To install the backend and UI methods, include the ``all`` extra:

.. code:: bash

   uv pip install "ansys-aedt-toolkits-common[all]"

Run from source
---------------

To modify the toolkit or use the examples, clone the repository and let
`uv <https://docs.astral.sh/uv/>`_ create the ``.venv`` virtual environment
with the development dependencies:

.. code:: bash

   git clone https://github.com/ansys/pyaedt-toolkits-common
   cd pyaedt-toolkits-common
   uv sync --group dev

See the `documentation <https://aedt.common.toolkit.docs.pyansys.com/version/stable/index.html>`_
for the installation guide, architecture, examples, and backend and UI API
references. The `example toolkit <https://aedt.common.toolkit.docs.pyansys.com/version/stable/getting_started/example_toolkit.html>`_
shows how to use the common components in a complete AEDT application.

Documentation and issues
~~~~~~~~~~~~~~~~~~~~~~~~
On the `Issues <https://github.com/ansys/pyaedt-toolkits-common/issues>`_ page,
you can report bugs and request features. You can also ask questions and share
ideas on the `Ansys Developer forum <https://discuss.ansys.com/>`_.

License
~~~~~~~
The PyAEDT Common Toolkit is licensed under the MIT license.

This toolkit makes no commercial claim over Ansys whatsoever.
The use of this toolkit requires a legally licensed copy of AEDT.
For more information, see the `Ansys Electronics <https://www.ansys.com/products/electronics>`_
page on the Ansys website.
