.. _introduction:

****************************************
Introduction to GNAT for Cross Platforms
****************************************

Cross platforms are where the compiler toolchain produces binaries for a target
that is not the same as the host. For GNAT, there are two types of cross
platforms: cross targets and bareboard targets. Cross targets are where the
target has an embedded operating system like VxWorks or Linux. Bareboard
targets are those where the run-times do not depend on operating system
services and can run directly on top of the processor. GNAT distinguishes the
two kinds of targets because there are differences between the two in workflow
and customizability of the run-time libraries.

The general workflow for GNAT for cross platforms is similar to GNAT for native
platforms, primarily through the support provided through the GNAT project
facility. To begin using GNAT with cross platforms, it's important to
understand the naming of the tools provided, and how to specify the target
and run-time library in GNAT projects.


.. _Toolchain_for_Cross_Platforms:

Toolchain for Cross Platforms
=============================

Most of the tools described in the :title:`GNAT User's Guide for Native
Platforms` are available for use on cross platforms. The major difference is
that the name of the cross tools includes the name of the target. For instance,
the cross *gcc* tool is invoked as ``<triplet>``-*gcc*, where ``<triplet>``
represents the canonical form for the cross target. This is either the same
as the name of the cross target (eg ``leon3-elf``) or it can be more complex:
e.g. *arm-eabi-gcc* for the ``arm-elf`` target, *aarch64-nto-qnx-gcc* for
``aarch64-qnx``, etc. This convention allows the installation of a native and
one or several cross-development environments on the same machine. An exception
to this is the GPRbuild tools, which are not prefixed by target, as they are
target-independent tools.

The rest of this manual generally refers to the tools with their simple native
names (e.g., *gcc*) when describing their generic functionality, and with their
full cross names (e.g., ``<triplet>``-*gcc*) when describing their invocation.

Note: gnatmake is not provided for bare-metal platforms, and is deprecated on
cross platforms and may not be available in the future. GPRbuild should be
used instead.

.. _Notes_for_the_installation:

Notes for the installation
--------------------------

Cross toolchain are highly dependent on the target system files (libraries,
headers, etc). Those files are often embedded in a single directory called
``sysroot``. Our compiler expects an environment variable holding its path
(e.g ``VSB_DIR`` for VxWorks or ``ENV_PREFIX`` for Linux).

GCC-based toolchains require headers to be adjusted, making them compatible.
This pass is usually called ``fixincludes``. On Linux hosts, ``doinstall``
script will call the tool performing that pass, so you must set up your
environment prior to the GNAT Pro installation. On Windows hosts, this pass
needs to be launched manually through ``<triplet>-mkheaders``.

Note: ``fixincludes`` are to be regenerated for every modification within
the target system files (e.g upgrades).


.. _Specifying_the_Target:

Specifying the Target
=====================

When using the GNAT Project facility, there are two ways to specify the target
to use: via the GPR project file or a command-line switch. The recommended
approach is to specify the target within a project file using the ``Target``
attribute:

.. code-block:: gpr

   project Demo is
      ...
      for Target use "arm-eabi";
      ...
   end Demo;

On the command line, you can use the *--target* switch to specify the run-time
library. For example, the following shows an invocation of ``gprbuild`` for an
ARM target:

::

   $ gprbuild --target=arm-eabi -P demo_leds.gpr

The names for the targets vary with the architecture of the intended platform,
and are documented in their specific sections. Note that the names are
reflected in the names of the cross-development versions of the AdaCore tools.


.. _Specifying_the_Run-Time_Library:

Specifying the Run-Time Library
===============================

.. index:: Specifying the Run-Time Library

The cross and bareboard compilers provide a set of run-time libraries offering
subsets of the Ada language for different use cases. These run-time libraries
differ by target and are documented in the corresponding target-specific
sections They may be selected via an attribute in the project's GPR project
file or as a command-line switch to GPRbuild.

The contents of a run-time library is located in a folder with that library
name (see :ref:`Customized_Bareboard_Run-Time_Libraries` for those files and
directories). If the library is installed in the default compiler toolchain
location, the library can be specified as a simple name. Otherwise, you must
specify an absolute or relative path to the named run-time library directory.

The recommended approach is to specify the run-time library through the project
file using the ``Runtime`` attribute:

.. code-block:: gpr

   project Demo is
      ...
      for Runtime ("Ada") use "embedded-stm32f4";
      ...
   end Demo;

Note the inclusion of the language name as the index to the attribute.

.. index:: --RTS=

On the command line, you can use the *--RTS=* switch to specify the
run-time library name.

.. _GNAT_CXX_for_Cross_Platforms:

GNAT C/C++ for Cross Platforms
==============================

.. _Supported_CXX_Version:

Supported C/C++ Version
-----------------------

Unless explicitly documented otherwise for a given platform, the most
recent version of C supported by GNAT is C18, and the most recent
version of C++ supported by GNAT is C++20.

.. _mixed_language_programming_gnatpro:

Mixed-Language Programming using GNAT Exclusively
-------------------------------------------------

For mixed Ada and C/C++ projects built using both GNAT (Ada) and
GNAT C++, the GNAT (Ada) and GNAT C++ toolchains must have
matching versions, and must both be installed at the same location.
In that configuration, both GNATbench and GPRbuild may be used to
build mixed Ada and C/C++ applications.

When compiling a mixed-language project, GNATBench or GPRbuild will insert
the relevant includes and switches automatically. For GPRbuild, the first
C/C++ compiler on the path will be selected; consequently, to use
GNAT C and/or GNAT C++ to compile C/C++ code, ensure that this
compiler appears on the path before the VxWorks compilers, or select it
explicitly using GPRconfig. The compiler selection happens automatically
when using GNATBench.
