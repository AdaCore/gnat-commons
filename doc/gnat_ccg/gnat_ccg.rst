Getting Started
---------------

This chapter provides an overview of the GNAT Pro CCG product and describes
how to use it to compile an application to run on your target.

Introduction
============

The GNAT Pro Common Code Generator (also known as "GNAT Pro CCG" and
referred to in this manual as "CCG") is a compiler based on the GNAT Pro
technology. You pass your source code, written in a subset of Ada, through
CCG and it generates C code with the same semantics. You complete the
process by compiling this code with a C compiler for your target. In a
sense, C is being used as a high-level and portable "assembly language" to
compile Ada source code.

When reading this this manual, you should also refer to the GNAT, GPRbuild,
and GNAT Studio documentation (User's Guides and Reference Manuals).

.. _Calling and Using CCG:

Calling and Using CCG
=====================

To most easily use CCG, you should create a project file (:file:`.gpr`) as
described in `Setting Up a Project File
<https://docs.adacore.com/codepeer-docs/users_guide/_build/html/running.html#setting-up-a-project-file>`_
in the CodePeer User's Guide and `GNAT Project Manager
<https://docs.adacore.com/gprbuild-docs/html/gprbuild_ug/gnat_project_manager.html>`_
in the GPRbuild User's Guide,.

You need to at least identify in that project file the directories where
you placed your Ada source files. You should, but aren't required to, also
specify an object directory, which is where CCG places the generated C
code. Here's an example of a project file:

.. code-block:: gpr

  project My_Project is
     for Source_Dirs use (".", "src1", "src2");  -- where your source files are
     for Object_Dir use "obj";  --  where CCG places the compilation output
     for Main use ("main_unit.adb");  -- the name of the main file

     package Compiler is
        for Switches ("Ada") use
          ("-gnatp");  -- switches used for compiling Ada files
     end Compiler;
  end My_Project;

To generate C code for your project, you run :file:`gprbuild` and specify
the special :code:`c` target, either via the ``--target`` command line
switch or the :code:`Target` project file attribute:

.. code-block:: sh

  $ gprbuild -p --target=c -Pmy_project

or:

.. code-block:: gpr

  project My_Project is
     for Target use "c";
     for Source_Dirs use ...;
     --  other project properties
  end My_Project;

.. code-block:: sh

  $ gprbuild -p -Pmy_project

:file:`gprbuild` knows which files need to be compiled, generates a
:file:`.c` file for each Ada unit in your project, and places them in your
project's object directory.  In the same directory, it also creates both
Ada and C versions of a binder procedure, which contains code to initialize
the runtime and invoke the main unit (for a commented example of a binder
file, see `this example
<https://docs.adacore.com/gnat_ugn-docs/html/gnat_ugn/gnat_ugn/example_of_binder_output.html>`_).

It's your responsibility to call your target C compiler and linker since
how to do that depends on your target's environment.  For example, if
you're using the GCC C compiler, you can do:

.. code-block:: sh

  $ cd obj
  $ gcc *.c -o main

The above doesn't include any runtime files in your program. See
:ref:`Using GNAT runtime files` for information on how to find and include
any runtime files you may need.

If you want to compile a file manually, you can use the :file:`c-gcc`
command with the same arguments you'd pass to the :file:`gcc` command when
using the native version of GNAT Pro as well as any needed CCG-specific
switches.

Supported Constructs, Libraries, and Needed Externals
-----------------------------------------------------

This chapter discusses which Ada features are supported by CCG, how to use
them (especially those that require run-time support), and when your
application needs to reference externally-provided functions.

Supported Constructs
====================

CCG supports a subset of Ada features. Some require run-time support; see
:ref:`Using GNAT runtime files` for more details.  Here's a list of the
constructs currently supported:

* packages (including child, separate, and generic packages)
* subprograms (including functions returning unconstrained arrays or
  dynamically sized records and separate, generic, nested, and overloaded
  subprograms)
* all discrete types whose base type has a size of up to 64 bits (128 bits
  base types are not supported)
* all other Ada types and subtypes
* all representation clauses, including packed arrays
* most attributes, including 'Image on scalars
* runtime checks
* assertions, preconditions, and postconditions
* raising an exception (with an explicit :code:`raise` or implicitly via a
  runtime check or an assertion failure), which is mapped to a call to a
  last chance handler subprogram unless caught within the same function
  that raised it.  See :ref:`Exception Handling` for more details.
* :code:`delay until` statement

The following Ada constructs are not currently supported:

* Those which require significant run-time support:

  * tasking
  * controlled types
  * interface types
  * interprocedural exception handling
  * storage pools

* :code:`'Image` on floating- and fixed-point types

* Assembly insertion

  If you need to include assembly code, you can do so by putting the
  assembly code in a separate file.

Other Ada features require library files that aren't currently included in
the set provided by CCG, but it's possible to add more runtime files to
support them; please contact AdaCore support if you need to do this.

.. _Ada Runtime:

Minimal Runtime
===============

CCG comes with a minimal runtime that includes the following packages:

* :code:`Ada`
* :code:`Ada.Assertions`
* :code:`Ada.Numerics`
* :code:`Ada.Numerics.Elementary_Functions` and :code:`Ada.Numerics.Long_Elementary_Functions`

  We include simplified versions of these packages that map directly to the
  underlying :file:`math.h` C library.

* :code:`Ada.Real_Time`

  * Support for :code:`Ada.Real_Time.Clock` requires you to provide the
    following two functions tailored for your target:

    .. code-block:: c

      unsigned long rts_monotonic_clock (void);
      /*  Returns time from the board/OS  */

      int rts_rt_resolution (void);
      /*  Returns resolution of the underlying clock used to implement
          Monotonic_Clock.  */

  * Support for the :code:`delay until` statement requires that you
    provide the following external function:

    .. code-block:: c

      void rts_delay_until (unsigned long t);
      /*  Delay until a given time as returned by rts_monotonic_clock  */

* :code:`Ada.Text_IO` and :code:`Text_IO`

  We include a simplified version for doing simple output of characters and
  strings, but not input. If you want to output other types, you can use
  the :code:`'Image` attribute to transform a value into a string.  This
  package depends on the C standard function :code:`putchar`.

* :code:`Ada.Unchecked_Conversion` and :code:`Unchecked_Conversion`
* :code:`Ada.Unchecked_Deallocation` and :code:`Unchecked_Deallocation`
* :code:`Interfaces`
* :code:`Interfaces.C`
* :code:`Interfaces.C.Extensions`
* :code:`Interfaces.C.Strings`
* :code:`System`
* :code:`System.Storage_Elements`
* :code:`GNAT`
* :code:`GNAT.Source_Info`

.. _Using GNAT runtime files:

Using GNAT runtime files
=========================

Some Ada constructs require support from GNAT runtime units.  You need to
include the files containing the units that support those constructs as
part of your C build if and only if you use these Ada constructs.

These constructs include:

* functions returning dynamically-sized objects
* the :code:`'Image` attribute
* packed array component sizes that aren't a power of 2
* exponentiation

You can locate the directory containing the runtime by executing the
following command:

.. code-block:: sh

  $ c-gnatls -v | grep adainclude

The corresponding :file:`.c` files for these units are located in the
:file:`adalib` directory and have been generated for the default (32 bits)
target configured in CCG.

If this default target is suitable, you can copy the needed C files to
your C build directory and compile these files with your target C compiler
in the same way you compile the C files generated by CCG. Your linker should
tell you about missing symbols, so successfully linking your Ada application
means you have included all needed GNAT runtime files.

If you are using a non-default target configuration, you must first
recompile each needed file.

If you you know exactly which runtime files you need and it's only a
few of them, you can use the following command on each of these files
individually (note the use of the ``-gnatpg`` switch):

.. code-block:: sh

  $ c-gcc -c <any relevant switches> -gnatpg </path/to/runtime/file>

This creates a new :file:`.c` file in the current directory.  You can
use it instead of the pre-built version of that file. Relevant
switches may include ``-gnateT`` and ``--target``, depending on your
requirements, and should be the same as those you use to compile the
rest of your application.

If you don't know which runtime files you need, or if you need more than a
few, you should instead first copy the contents of the :file:`adainclude`
directory into a local directory in your project, e.g:

.. code-block:: sh

  $ cp -pr `c-gnatls -v | grep adainclude` .

Then create a project file named :file:`rts.gpr` that you will use to
compile this local copy of adainclude:

.. code-block:: gpr

  project RTS is
     for Source_Dirs use ("adainclude");
     for Object_Dir use "obj";  --  you can use the same object directory
                                --  as your main project

     package Compiler is
        for Switches ("Ada") use ("-gnatpg");
        --  Add other relevant switches such as --target=
     end Compiler;
  end RTS;

Finally, add a :code:`with "rts"` in your main project file, e.g:

.. code-block:: gpr

  with "rts";
  project Main is
    ...
  end Main;

When you've done this, building your main project will also compile
the runtime files you need. E.g.:

.. code-block:: sh

  $ gprbuild -Pmain --target=c

The above command will compile your project, including all the runtime
files it uses, and generate the corresponding C files in the object
dir specified in :file:`rts.gpr`.

You need to take an additional step if your code is using the
secondary stack. You need to explicitly compile the file
:file:`s-sssita.adb`:

.. code-block:: sh

  $ gprbuild -q -c -u -Pmain s-sssita.adb --target=c

See also :ref:`Composite Assignment and Comparison` for other external
dependencies generated by CCG.

.. _Composite Assignment and Comparison:

Composite Assignment and Comparison
===================================

To support composite assignments (records and arrays), CCG may generate
calls to the standard C routines :code:`memcpy` and :code:`memmove`.
Similarly, CCG may generate calls to :code:`memcmp` for composite
comparisons.

If your target C compiler doesn't provide these routines, you have several
options:

- remove the composite assignments or comparisons from your code, for
  example by replacing array assignments with loops over each element

- provide your own implementation of these functions

For example, here's a simple implementation of :code:`memcpy` that you
can add as part of your project, assuming you placed :code:`#include
<stddef.h>` earlier in your file:

.. code-block:: c

   void *
   memcpy (void *dest, const void *src, size_t n)
   {
     char *src_p = (char *) src;
     char *dest_p = (char *) dest;
     size_t i;

     if (n == 0)
       return dest;

     /* Copy contents of src[] to dest[] backwards. Coding the loop this way
        properly handles the case of n == SIZE_MAX. */

     i = n - 1;
     do {
       dest_p[i] = src_p[i];
     } while (i-- > 0);

     return dest;
   }

Similarly for :code:`memmove`:

.. code-block:: c

   void *
   memmove (void *dest, const void *src, size_t n)
   {
     char *src_p = (char *) src;
     char *dest_p = (char *) dest;
     size_t i;

     if (n == 0)
       return dest;

     /* This function must handle overlapping memory regions
        for the source and destination. If the destination buffer
        is located in the middle of the source buffer, we copy
        backwards. Otherwise, we copy in the forward direction.     */

     if (dest > src && dest < src + n)
       {
         i = n - 1;
         do {
           dest_p[i] = src_p[i];
         } while (i-- > 0);
       }
     else
       {
         /* Copy in two parts to properly handle the case of n == SIZE_MAX */
         for (i = 0; i < n - 1; i++)
           dest_p[i] = src_p[i];

         /* i == n - 1 at this point */
         dest_p[i] = src_p[i];
       }

     return dest;
   }

And :code:`memcmp`:

.. code-block:: c

   int
   memcmp (const void *s1, const void *s2, size_t n)
   {
     char *s1_p = (char *) s1;
     char *s2_p = (char *) s2;
     size_t i;

     if (n == 0)
       return 0;

     for (i = 0; i < n - 1; i++)
       {
         if (s1_p[i] < s2_p[i])
           return -1;
         else if (s1_p[i] > s2_p[i])
           return 1;
       }

     /* i == n - 1 at this point */
     if (s1_p[i] < s2_p[i])
       return -1;
     else if (s1_p[i] > s2_p[i])
       return 1;
     else
       return 0;
   }

Ada Features Useful for Generating C Code
-----------------------------------------

There are some features of the Ada language that are especially useful in
the context of CCG. We discuss them in this chapter.

Relevant Pragmas
================

CCG supports most Ada and GNAT pragmas.  The following are particularly
relevant for CCG. You can find more details about them in the `GNAT
Reference Manual
<https://docs.adacore.com/gnat_rm-docs/html/gnat_rm/gnat_rm.html>`_.

* :code:`pragma Restrictions (No_Dynamic_Sized_Objects)`

  Ensure that code doesn't contain objects of dynamic size, which require
  the use of :code:`alloca` or dynamic sized C objects, since these aren't
  supported by all C compilers. You can't use this pragma when your sources
  have tagged types since dispatch tables require dynamically-sized record
  types.

* :code:`pragma Restrictions (No_Multiple_Elaboration)`

  When this restriction is active, CCG is allowed to suppress the
  elaboration variable normally associated with the unit, even if the unit
  has elaboration code. This variable is typically used to check for access
  before elaboration and control multiple elaboration attempts.  You may
  want to use this pragma to reduce the size of the generated code and
  lower the number of global symbols in C files.

* :code:`pragma Discard_Names`

  Removes the generation of internal strings, in particular for enumeration
  types, generating simpler and smaller C code. This pragma also disables
  the support for :code:`'Image` on enumeration types.

* :code:`pragma Suppress_Exception_Locations`

  Suppress messages associated with exceptions (in particular assertions,
  preconditions, postconditions, and predicates) to reduce the memory
  footprint.

Dynamic Memory Handling
=======================

CCG supports the use of dynamic memory by generating calls to the standard
C functions :code:`malloc` (for allocation) and :code:`free` (for
deallocation). If you use dynamic memory in your Ada sources, your C
compiler's library or your own code must provide one or both of those
functions.

.. _Enabling Checks:

Enabling/Disabling Runtime Checks
=================================

By default, CCG enables all runtime checks except overflow checks. If you
want to suppress the generation of checks (e.g. because they have been
proven by the SPARK toolset or for efficiency purposes), you can do one of
the following:

* use the ``-gnatp`` compiler switch, which disables all runtime checks

* place the follwing in your configuration file (named :file:`config.adc`
  by default):

  .. code-block:: ada

    pragma Suppress (All_Checks);

  To enable the use of :file:`config.adc` as your configuration file, you
  need to add the following to your project file:

  .. code-block:: gpr

    for Global_Configuration_Pragmas use "config.adc";

* selectively use :code:`pragma Suppress` in a source or configuration file
  to suppress some checks or to suppress checks only for certain packages
  or subprograms, e.g.:

  .. code-block:: ada

    pragma Suppress (Range_Checks);  -- suppress range checks only

  or in a source file:

  .. code-block:: ada

    procedure Proc1 is
       pragma Suppress (All_Checks);  -- suppress all checks for this procedure
    begin
       -- ...

See the GNAT documentation for more details.

Enabling/Disabling Runtime Assertions
=====================================

By default, CCG doesn't generate code for assertions (including pre- and
postconditions). You have several ways to enable assertions in the
generated code:

* use the ``-gnata`` compiler switch to enable all assertions.
* use :code:`pragma Assertion_Policy` to selectively enable or disable
  assertions.

See the GNAT documentation for more details.

.. _Exception Handling:

Exception Handling
==================

If you enable any runtime checks or assertions or if you have explicit
:code:`raise` statements in your source and these aren't caught by
exception handlers in the same function in which they're raised, CCG
generates calls (conditional in case of a runtime check or assertion) to a
subprogram with the following C profile:

.. code-block:: c

  extern void __gnat_last_chance_handler (const char *file, int line);

You must provide this function as part of your code in those circumstances.
The parameter :code:`file`, if not :code:`NULL`, is a C string
(null-terminated) with the name of the Ada file where the exception was
raised. The second parameter corresponds to the line number in that file.
This function can perform some activities (e.g., logging) and is
responsible for stopping or restarting the application. If this function
returns normally, further execution is undefined.

Inserting C Fragments
=====================

You may find it useful to insert compiler-specific code fragments into the
generated C code.

For example, to include :code:`#pragma` directives, you can use
:code:`pragma Annotate` as follows:

.. code-block:: ada

  pragma Annotate (CCG, C_Pragma, "insert pragma contents");

which inserts:

.. code-block:: c

  #pragma insert pragma contents

in the C code starting on a new line at column 1.

To generate an :code:`#include` directive, you can use :code:`pragma
Annotate` as follows:

.. code-block:: ada

  pragma Annotate (CCG, Include, "filename.h");

which inserts:

.. code-block:: c

  #include "filename.h"

in the C code starting on a new line at column 1.

You can also use a more general syntax to insert arbitrary code:

.. code-block:: ada

  pragma Annotate (CCG, Verbatim, "any valid C code");

which will insert whatever code you specified on a new line starting in
column one.

You should use this capability with great care and manually review the
resulting output for correctness. CCG makes no attempt to verify the
contents of the C code provided, so improper use of this pragma may
generate invalid or incorrect C code.

CCG tries to generate C code for objects and subprograms in the same order
as in the original Ada source and hence tries to place these insertions at
locations in the C source that correspond to their placement in the Ada
source, but this isn't always possible and CCG doesn't guarantee that the
location of the inserted C code is what you expect. You should always
manually review the placement of each to verify it was placed where you
expected.

Because of how CCG processes types, using these fragments to change the way
that types are handled probably won't produce the desired effects. See the
following chapter for ways to affect the processing of types.

If you manually include one or more :file:`.h` files in your C output, you
can indicate that an external function or global you wish to use is to
defined in one of those files and that CCG is not to produce a declaration
for it by prefixing '#' in front of the external name of the function. For
example:

.. code-block:: ada

     function F return Integer
       with Import, Convention => C, External_Name => "#f";
     X : Integer with Import, External_Name => "#x";

When you do this, CCG refers to function :code:`F` using an external name
of :code:`f`, but won't generate a declaration for this function. Likewise,
it will refer to the global :code:`X` using an external name of :code:`x`,
but won't generate a declaration for the global.  It's your responsibility
to provide proper definition of any such functions and globals in a file
you specify in a :code:`pragma Annotate` directive.

If you aren't certain what that definition should look like, you may want
to first omit the '#', see what the definition is, and then copy that into
your :code:`include` file.

.. _Defining Your Target Environment:

Defining your Target Environment
--------------------------------

Most users of CCG are generating code for a very specific environment,
consisting of a target CPU, a target C compiler, and other supporting tools
and libraries. To make the most effective use of CCG, you need to describe
your environment. This chapter tells you how to do that.

Compiler Structure
==================

CCG uses the GNAT Pro front end and the LLVM backend to generate LLVM IR
(Internal Representation) and then translates the LLVM IR into C.  The LLVM
IR is a portable assembly language with an infinite number of named
registers and in SSA (Static Single Assignment) format. Each switch you
specify affects the way the front end processes Ada code, the way Ada code
is translated into LLVM IR, or the way the generated LLVM IR is translated
to C.

Each object in the LLVM IR has a type. The most common ``first class``
types are:

* :code:`void`

* :code:`i<n>`

  an ``n`` bit integer type

* :code:`float`

  a 32-bit floating-point value

* :code:`double`

  a 64-bit floating-point value

Composite types include pointers, arrays, records, and functions.

For example, consider the following tiny Ada function:

.. code-block:: ada

   function Add (X, Y : Integer) return Integer is
   begin
      return X + Y;
   end Add;

This generates the following LLVM IR (not including debug information):

.. code-block::

   ; ModuleID = 'add.adb'
   source_filename = "add.adb"
   target datalayout = "e-m:e-p:32:32-p270:32:32-p271:32:32-p272:64:64-f64:32:64-f80:32-n8:16:32-S128"
   target triple = "i386-linux"

   define i32 @_ada_add(i32 %x, i32 %y) {
   entry:
     %0 = add nsw i32 %x, %y
     ret i32 %0
   }

.. _Basic Switches:

Basic Switches
==============

Here are some switches you can use to influence the generation of C
code:

* ``-g``

  Enable debug information. In this context, debug information means
  generating `#line` directives; see :ref:`Debugging`.

* ``-gnatL``

  Include the original Ada code interspersed as C comments in the generated
  code.  You can use this option to help debug the C code; see
  :ref:`Debugging`.

* ``-gnatp``

  Suppress all runtime checks; see :ref:`Enabling Checks`.

* ``-gnata``

  Enable all assertions; see :ref:`Enabling Checks`.

* ``-O[123s]``

  Generate optimized C code. By default, CCG performs no optimization when
  generating C code (``-O0``). ``-O1`` enables many optimizations, ``-O2``
  enables even more (and more computation intensive) optimizations, and
  ``-O3`` enables maximum optimization. ``-Os`` is similar to ``-O2`` and
  will favor code size when possible. These optimizations don't include
  target-specific optimizations, so you should also pass an optimization
  switch to your C compiler if you want the highest code performance.

* ``-fuse-gnat-allocs``

  GNAT LLVM generates calls to :code:`__gnat_malloc` and :code:`__gnat_free`
  for allocation and deallocation, respectively. By default, CCG generates
  calls to :code:`malloc` and :code:`free`. When you specify this switch,
  CCG generates C code calling the GNAT versions of these functions.

* ``-fuse-stdint``

  Use C types defined in :file:`<stdint.h>` instead of the predefined
  C types for integers. See :ref:`Output File Organization and Naming`
  for an example of how this changes the output. Note that CCG will
  still use the type name in :code:`Interfaces.C` for Ada types in or
  derived from those in that unit even if you specify this switch.

* ``-fprefer-packed``

  Most records are internally represented as packed. By default, CCG tries
  to write each record's C equivalent as a non-packed record when
  possible. Specify this switch if you want to suppress this rewriting and
  have CCG keep most records packed. This switch is illegal if you indicate
  your target C compiler doesn't support packing.

* ``-emit-header``

  Emit a header file (:file:`<source basename>.h`) instead of generating a
  C file. You can include this file, which contains only type, variable,
  and function declarations, in manually-written C code. CCG also includes
  C declarations of public Ada enumeration types into this file even though
  those enumeration type names won't appear in the generated C code.  These
  files aren't needed or referenced by code generated by CCG. See
  :ref:`Calling Ada Code from C Code` for more information on using these
  files.

* ``-header-inline={none,inline,inline-always}``

  When you specify ``-emit-header``, you use this switch to tell CCG which,
  if any, bodies of inlined functions it should write to the :file:`.h`
  file. The default is ``none``.

Target Configuration
====================

You can specify attributes of both your target CPU and target C compiler.
The next few sections discuss parameters for your target CPU.

When using CCG, the code for your target is generated by your target C
compiler and it's responsible for data and memory layout and alignment.
However, there are many case where CCG needs to know, in detail, what the C
compiler you're using will do in those areas. It needs this information,
for example, to know what size objects are and when it needs to take
actions to override the C compiler's default (such as needing to pack a
struct or add an alignment attribute). This section describes how you tell
CCG about what your C compiler will do. You need to do this to ensure that
CCG generates correct code. But keep in mind that this information is only
used for that specific purpose: the actual storage layout is determined by
your target C compiler.

By default, CCG assumes a 32-bit, little-endian target. To describe your
actual target, you may need to specify parameters that provide details
about your target, including its endianness and the sizes and alignments of
pointer and integer types. The starting point for all target
parameterization is what's known as a "target triple", whose full form is
three values separated by dashes. Usually only two are specified: the
architecture and the operating system. For example, :code:`x86-linux`.

A CCG binary is built with a subset of the targets supported by LLVM. To
display both the current triple and the list of included targets, include
the ``--dump-targets`` switch when compiling a file. Each target
corresponds to a set of supported triples that start with a name related to
that target. Currently, CCG includes support for the 32-bit :code:`x86` and
64-bit :code:`x86-64` targets (triples starting with :code:`i386` and
:code:`x86_64`, respectively), as well as AArch64 targets (triples starting
with :code:`aarch64`, :code:`aarch64_32`, and :code:`aarch64_be`). For all
targets, the supported operating systems include :code:`linux`,
:code:`elf`, and :code:`windows`.

You should start with the target supported by the CCG binary that's closest
to your target. For example, for a 64-bit target that doesn't use an
operating system, you'd start with a target triple of :code:`x86_64-elf`
and for a 32-bit embedded Linux system, you'd start with
:code:`i386-linux`. Then further modify target parameters, if needed, by
providing an LLVM data layout string (see :ref:`LLVM Data Layout String`),
a target configuration file (see :ref:`Configuration File`), or both.

Because CCG is generating C code and not machine code, there's no
requirement that your CPU be that given by the target triple (and indeed it
often won't be), just that you ensure that all the relevant target
parameters (data sizes and layout information) used by CCG correspond to
those of your target CPU. You provide these parameters using the following
switches:

* ``-mtriple=``
* ``--target=``

  The supported LLVM triple closest to your target. For ``--target``, you
  can specify both a target triple and an LLVM data layout string,
  separated by a colon, but this use is deprecated in favor of the
  ``--layout`` switch below.

* ``--layout=``

  A LLVM data layout string for your target, if needed.

* ``-gnateT=``

  A target configuration file for your target, if needed.

.. _LLVM Data Layout String:

LLVM Data Layout String
=======================

The LLVM Data Layout String describes how data is laid out in memory.  It
consists of a list of specifications separated by minus signs.  Each
specification starts with a letter and may include other information to
define some aspect of the data layout.  You can find documentation of the
full syntax of the LLVM data layout string in the `LLVM Language Reference
Manual <https://releases.llvm.org/16.0.0/docs/LangRef.html#data-layout>`_.

Unlike the target configuration file discussed in
:ref:`Configuration File`, this string only describes the way the target
lays out and aligns objects of various sizes, not the sizes used for
various types (such as :code:`int`).  For the most precise description of a
target, you may need to specify both an LLVM Data Layout String and a
target configuration file.

As stated in its documentation, LLVM constructs the data layout for a given
target by starting with a default set of specifications which are then
overridden by any specifications in the data layout string.

The most relevant default specifications are below:

* e

  little endian

* p:64:64:64

  64-bit pointers with 64-bit alignment.

* S0

  natural stack alignment is unspecified

* i1:8:8

  i1 is 8-bit (byte) aligned

* i8:8:8

  i8 is 8-bit (byte) aligned

* i16:16:16

  i16 is 16-bit aligned

* i32:32:32

  i32 is 32-bit aligned

* i64:32:64

  i64 has ABI alignment of 32-bits but preferred alignment of 64-bits

* f32:32:32

  float is 32-bit aligned

* f64:64:64

  double is 64-bit aligned

* a:0:64

  aggregates are 64-bit aligned

The relevant portion of two sample LLVM data layout strings are:

* :code:`e-m:e-p:32:32-f64:32:64-f80:32-n8:16:32-S128`.

  a data layout string corresponding to the LLVM target triple
  :code:`i386-linux`

* :code:`E-n32-A0-p32:32f64:0:0-i64:0:0`

  a data layout string for a PowerPC 750 processor configured as big-endian

.. _Configuration File:

Target Configuration File
=========================

If you choose to specify a target configuration file, you can reference
it in your project file as follows:

.. code-block:: ada

  package Builder is
     for Global_Compilation_Switches ("Ada") use
       ("-gnateT=" & project'Project_Dir & "/target.atp");
  end Builder;

where :file:`target.atp` is a file you've placed in the same directory
as your project file and which contains your target's
parameterization.  The format of this file is described in the `GNAT
User's Guide
<https://docs.adacore.com/gnat_ugn-docs/html/gnat_ugn/gnat_ugn/building_executable_programs_with_gnat.html#alphabetical-list-of-all-switches>`_
as part of the description of the ``-gnateT`` switch.

Note that CCG only supports integer types up to 64 bits, so you can't
specify a value of 128 for any of these parameters.

Here's an example of a configuration file for a bare board PowerPC 750
processor configured as big-endian::

  Bits_BE                       1
  Bits_Per_Unit                 8
  Bits_Per_Word                32
  Bytes_BE                      1
  Char_Size                     8
  Double_Float_Alignment        0
  Double_Scalar_Alignment       0
  Double_Size                  64
  Float_Size                   32
  Float_Words_BE                1
  Int_Size                     32
  Long_Double_Size             64
  Long_Long_Size               64
  Long_Long_Long_Size          64
  Long_Size                    32
  Maximum_Alignment            16
  Max_Unaligned_Field          64
  Pointer_Size                 32
  Short_Enums                   0
  Short_Size                   16
  Strict_Alignment              1
  System_Allocator_Alignment    8
  Wchar_T_Size                 32
  Words_BE                      1

  float          6  I  32  32
  double        15  I  64  64
  long double   15  I  64  64

.. _Describing the Target Compiler:

Describing the Target Compiler
==============================

To allow CCG to generate the C code most appropriate for your environment,
you may need to specify some information about the C compiler you're using
to compile the generated code.  You can specify one of a list of C
compilers closest to your compiler as a starting point and, if necessary,
provide options to further tune the code to that required by your target
compiler. This is important in the case of extensions to C, such as those
required to specify that records are packed or that objects require
nondefault alignment or need to be placed by the linker in nondefault
sections.

Here are the switches you can use to provide that information:

* ``-c-compiler=<compiler-name>``

  Tells CCG the compiler family you're using. It uses this to set initial
  values of the target compiler parameters.  CCG currently supports the
  values :code:`gcc`, :code:`clang`, :code:`msvc`, and :code:`generic`. The
  default is :code:`gcc`. Use the :code:`generic` option for a C compiler
  that doesn't support any extensions to the C language.

* ``-c-target-<parameter-name>=<value>``

  Sets the value of target parameter ``parameter-name`` to the specified
  value.  See :ref:`Target Compiler Parameters` for a list of parameters
  and their possible values.

* ``c-target-modifier-<modifier-name>=<value>``

  Sets the value of the modifier ``modifier-name`` to the specified
  value. A *modifier* is a string that's added to a declaration to specify
  some attribute, such as packing or alignment. Different compilers, such
  as GCC and MSVC, use different syntax for such modifiers. You specify the
  string to use for a modifer as ``value``. If that modifier has a
  parameter, such as an alignment or section name, indicate the place to
  put that value with a percent character. If your target compiler doesn't
  support a modifier, specify a string of just a dollar sign (but see the
  description of :code:`packed-mechanism` below for a special case
  involving packing).  The default value for a modifier (which is not
  output in the target parameter file) is the syntax used for GCC. For
  example, the default :code:`section` modifier is
  ``-c-target-modifier-section=__attribute__((section(%))``.

  You can specify the names to be used for custom modifiers by using the
  target parameters discussed in :ref:`Target Compiler Parameters`. The
  following modifiers are built in to CCG:

    * ``aligned``

      Indicates that this declaration requires a nondefault alignment;
      the alignment is the parameter for this modifier.

    * ``always_inline``

      Indicates that the subprogram being declared is to always be inlined.

    * ``noreturn``

      Indicates that the subprogram being declared will never return.

    * ``packed``

      Indicates that the record being declared needs to be packed; see
      :ref:`Records Bitfields and Packing`.

    * ``section``

      Specifies the section into which the linker is to place the object
      being declared.

    * ``stdcall``

      Specifies how the compiler marks functions using StdCall calling
      convention.

* ``-c-target-file=<filename>``

  Reads compiler target parameters and modifiers from :file:`filename`. You
  write this file with one parameter or modifier per line, each of the form
  ``<parameter-name>=value`` or ``modifier-<modifier-name>=value``.

* ``--dump-c-parameters=<filename>``

  Creates :file:`filename` containing the current values (after processing
  all previous switches) of the compiler target parameters and modifiers.
  This file is in the format read by the ``-c-target-file`` switch.

With the default values, the compiler target file looks like this:

.. code-block::

    version=1999
    indent=2
    max-depth=10
    always-brace=False
    parens=warns
    have-includes=True
    inline-always-must=True
    inline-style=std
    code-section-modifier=section
    declare-section-modifier=$
    packed-mechanism=modifier

When specifying ``-c-compiler=msvc``, it looks like this:

.. code-block::

    version=1999
    indent=2
    max-depth=10
    always-brace=False
    parens=warns
    have-includes=True
    inline-always-must=True
    inline-style=std
    code-section-modifier=code-seg
    declare-section-modifier=decl_sect
    packed-mechanism=pragma
    modifier-section=__declspec(allocate(%))
    modifier-code-seg=__declspec(code_seg(%))
    modifier-decl_sect=#pragma section(%)
    modifier-always_inline=$
    modifier-noreturn=__declspec(noreturn)
    modifier-aligned=__declspec(align(%))
    modifier-stdcall=__stdcall;

.. _Target Compiler Parameters:

Target Compiler Parameters
==========================

Here is a list of the parameters you can use to tune the generated C code
for your target C compiler:

* ``version``

  The version of the C standard that CCG is generating code for. The
  default is C99. CCG uses this to determine how to generate C
  corresponding to some Ada features. For example, we use empty brackets
  for C99 or later as the dimension of an array to show that it's of
  variable length.  For C versions older the C90, we don't support
  :code:`alloca`.

  You can specify this parameter in a number of ways. For example, for C90
  you can write ``90``, ``1990``, or ``C90``.

* ``indent``

  The number of characters to indent the generated code by at each level
  of nesting. The default is 2.

* ``max-depth``

  The maximum allowable nesting depth of constructs. If CCG needs to
  generate nesting beyond this point, it generates a branch to out-of-line
  code. The default is 10.

* ``always-brace``

  True if CCG is to always write C lexical blocks using braces even if
  they're only a single line. The default is :code:`False`.

* ``have-includes``

  True if CCG is to write :code:`#include` lines for the standard C include
  files. The default is True.

* ``parens``

  Tells CCG when to output parentheses. You can select one of the following
  options:

  * ``always``

    Output parentheses around each subexpression. Specify this if you
    suspect problems due to precedence issues or if you prefer reading
    C code with the precedence explicit.

  * ``normal``

    Only output parentheses when they aren't implied by the precedence rules.

  * ``warns``

    Output parentheses when they aren't implied by the precedence rules or
    if your C compiler will issue warning in cases where the precedence
    is correct but looks suspicious. This is the default.

* ``inline-always-must``

  In some C compilers, such as :code:`clang`, :code:`Inline_Always` means to
  make a best try at inlining, but be silent if the function can't be
  inlined. In others, such as :code:`gcc`, if the function can't be inlined,
  it issues a warning (or error, depending on the warning mode). The value
  of this option says which is the case. The default is :code:`True`.

* ``inline-style``

  The standard way of requesting a C function be inlined is to use the
  keyword :code:`inline`. MSVC supports :code:`__inline` and some older
  versions only support that form. Specify the value :code:`std` for this
  parameter to use the standard form and :code:`msvc` for the MSVC form.
  The default is :code:`std`. (Because most versions of MSVC support the
  standard form, specifying ``-c-compiler=msvc`` does not change this
  parameter.)

* ``code-section-modifier``

  In some compilers, such as MSVC, you indicate that the linker is to put a
  function in a nondefault section in a different manner than you would
  indicate a nondefault section for data.  For such a compiler, use this
  parameter to supply the name of a modifier to use to indicate the code
  section.  You will usually need to specify a syntax for that modifier
  using the ``-c-target-<modifier>=<value>`` switch. For example, for MSVC,
  you could have ``-c-target-declare-section-modifier=decl_sect`` and
  ``c-target-modifier-code-seg=__declspec(code_seg(%))``. The default is
  :code:`section`.

* ``declare-section-modifier``

  In some compilers, again such as MSVC, if you specify a linker section
  name for data (but not functions), that section must be separately
  declared. For such a compiler, use this modifier to specify the syntax to
  declare that section. For example, you could specify
  ``-c-target-declare-section-modifier=decl_sect`` and
  ``-c-target-modifier-decl_sect="#pragma section(%)"`` for MSVC.  If such
  a declaration isn't needed, specify a dollar sign as the name of the
  modifier (this is the default).

* ``packed-mechanism``

  CCG currently supports compilers that use one of two methods to indicate
  that a record is packed. You specify which, if any, of those methods is
  used by your compiler by setting this parameter to one of the following
  values:

  * ``modifier``

    Specify this value if your compiler uses a modifier (:code:`packed`)
    to declare a record as packed.

  * ``pragma``

    Specify this value if your compiler uses pragmas (in the MSVC syntax)
    to indicate that a record is packed.

  * ``none``

    Specify this value if your compiler supports neither of those ways to
    denote that a record must be packed. In this case, CCG generates an
    error if your program requires packing in order to be correctly
    compiled. If your compiler supports a different mechanism than the
    above and you want to use packed records, please contact AdaCore
    support.

Using and Understanding the Generated C Code
--------------------------------------------

In most cases, you can view the C produced by CCG in much the same manner
as you'd view assembly code in a native environment: something you don't
need to look at or understand. But there are times, especially when
debugging or if you have a mixed C and Ada environment, where you need to
be able to understand the C code produced by CCG and relate it to your Ada
program. This chapter contains information to help you in those situations,
as well as tips to help you debug your program when using CCG.

.. _Output File Organization and Naming:

Output File Organization and Naming
===================================

As discussed above, CCG generates one C file (named :file:`<source
basename>.c`) for each compiled Ada source file. Each file contains all the
statements and declarations for the unit spec and body, including
declarations for any external data and subprograms used by the spec and
body.

You can request CCG to instead generate a header file for a compiled Ada
source file by specifying the ``-emit-header`` switch (see
:ref:`Basic Switches`). This causes CCG to generate a separate
:file:`<source basename>.h` file, intended for use in manually-written C
code, that includes all the type, subprogram, and data declarations. You
can specify the ``-header-inline`` switch to say which, if any, inlined
functions CCG should also include in that file.

CCG encodes each global entity (variable, constant, subprogram) into a name
that's fully documented in GNAT source file :file:`exp_dbug.ads`. In
general, entities in package :code:`Pack1` are translated into C symbols
named :code:`pack1__<entity>` (all lowercase). For example, subprogram
:code:`Pack1.Subprogram1` becomes a C function called
:code:`pack1__subprogram1`.

Here's an example in Ada, showing the translation into C with the default
switches:

.. code-block:: ada

   pragma Restrictions (No_Multiple_Elaboration);
   package Pack1 is
      type Enum is (A, B, C) with Discard_Names;

      X : Enum;
      Y : Float;
  end Pack1;

.. code-block:: c

   #include <string.h>
   #include <stdlib.h>

   unsigned char pack1__x = 0;
   float pack1__y = 0.0e+00f;

If you specify the ``-fuse-stdint`` switch, the resulting file will
look like this:

.. code-block:: c

   #include <string.h>
   #include <stdlib.h>
   #include <stdint.h>

   uint8_t pack1__x = 0;
   float pack1__y = 0.0e+00f;

.. _Calling Ada Code from C Code:

Calling Ada Code from C code
============================

To call Ada subprograms and use corresponding data structures from C code,
you can :code:`#include` any needed :file:`.h` files that CCG generated
when you specified the ``-emit-header`` switch.  Using the example from the
previous section, CCG produced a file :file:`pack1.h` containing:

.. code-block:: c

   #ifndef PACK1_ADS_H
   #define PACK1_ADS_H

   enum  {
       pack1__enum__a = 0,
       pack1__enum__b = 1,
       pack1__enum__c = 2
   };

   typedef int8_t pack1__enum;


   extern unsigned char pack1__x;
   extern float pack1__y;

   #endif /* PACK1_ADS_H*/

If you want to include these definitions for :file:`pack1.ads` in any of
your C files, you need to put the following line in each of those files:

.. code-block:: c

  #include "pack1.h"

Note that the first two and the last line of :file:`pack1.h` allow you to
include that file multiple times.

Also note that :file:`pack1.h` doesn't supply a tag for the C enum
corresponding to the Ada type :code:`Enum`, but instead provides a
:code:`typedef`. This is because C compilers use an :code:`int` or wider
integral type for enums, but Ada, by default, uses the smallest integer
type that holds the enum values.

.. _Debugging:

Debugging
=========

You have several options for debugging the generated code, each with
some associated limitations:

* host debugging using a native Ada compiler

  This is a possibility if you can run some or all of your application on a
  system supported by GNAT Pro.  This option provides a powerful debugging
  experience, but doesn't allow debugging target-specific issues.

* debugging the generated C code using a C debugger

  This option requires no specific toolchain support and allows debugging
  target-specific issues, but requires you to become familiar with the
  generated C code. Using the ``-gnatL`` switch can help debugging the C
  code by having the Ada code also available as comments; see
  :ref:`Basic Switches`. If you specify an optimization switch other than
  ``-O0``, it may be difficult to relate the C code to the Ada code even
  when you also specify ``-gnatL``.

* debugging the Ada code on your target using a C debugger

  You can enable this hybrid solution by including the ``-g`` compiler
  switch to CCG, including the corresponding debug switch for your target's
  C compiler, and using your target's C debugger. When you specify this
  switch, CCG inserts ``#line`` directives in the generated C code, so that
  messages (errors or warnings) from the C compiler are redirected to the
  Ada source code and debug information points to the Ada code, allowing
  you to perform step-by-step debugging at the Ada source level. This
  capability depends on the ability of your target C compiler to properly
  handle ``#line`` directives pointing to external non-C files.  You also
  need some knowledge of the generated C code to display values of Ada
  variables properly, in particular to use the proper encoding for global
  variables and subprograms.

Simple Code Generation Example
==============================

Let's look at the following package, which uses built-in features of Ada,
in this case exponentiation and a function returning an array:

.. code-block:: ada

   package P is

      type Int is private;
      type Int_Array is array (1 .. 10) of Int;

      function Square (X : Int) return Int;
      function Square (X : Int_Array) return Int_Array;

   private
      type Int is new Integer;
   end P;

.. code-block:: ada

   package body P is

      function Square (X : Int) return Int is
      begin
         return X ** 2;
      end Square;

      function Square (X : Int_Array) return Int_Array is
         Result : Int_Array;
      begin
         for J in X'Range loop
            Result (J) := X (J) ** 2;
         end loop;

         return Result;
      end Square;

   end P;

CCG generates the following C code when compiled with
``c-gcc -c -gnatp -gnatL p.adb``:

.. code-block:: c

   #include <string.h>
   #include <stdlib.h>

   /* 1: package body P is */
   typedef int ccg_a1[10];

   short p_E = 0;
   int p__square (int);
   void p__square__2 (ccg_a1 *, ccg_a1 *);

   /* 3:    function Square (X : Int) return Int is */
   int p__square (int x)
   {
   /* 4:    begin */
   /* 5:       return X ** 2; */
     return x * x;
   }

   /* 6:    end Square; */
   /* 8:    function Square (X : Int_Array) return Int_Array is */

   void p__square__2 (ccg_a1 * _return_, ccg_a1 * x)
   {
   /* 9:       Result : Int_Array; */
     ccg_a1 result;
  /* 10:    begin */
  /* 11:       for J in X'Range loop */
     int j;
     int ccg_v2;

     j = 1;

  /* 12:          Result (J) := X (J) ** 2; */
  ccg_l3:
     result[j - 1] = (*x)[j - 1] * (*x)[j - 1];
     ccg_v2 = j;
     j = ccg_v2 + 1;
     if (ccg_v2 == 10)
   /* 13:       end loop; */
   /* 15:       return Result; */
       {
         memcpy ((char *) _return_, (char *) &result, 40);
         return;
       }

     goto ccg_l3;
   }
  /* 16:    end Square; */
  /* 18: end P; */

We've used the ``-gnatL`` switch to include the Ada source before the C
code generated from each line of Ada.

And if you enable the optimizer via ``c-gcc -c -O -gnatp -gnatL p.adb``,
CCG generates the following:

.. code-block:: c

   #include <string.h>
   #include <stdlib.h>

   /* 1: package body P is */
   typedef int ccg_a1[10];

   short p_E = 0;
   int p__square (int);
   void p__square__2 (ccg_a1 *, ccg_a1 *);

   /* 3:    function Square (X : Int) return Int is */
   int p__square (int x)
   {
   /* 4:    begin */
   /* 5:       return X ** 2; */
     return x * x;
   }

   /* 6:    end Square; */
   /* 8:    function Square (X : Int_Array) return Int_Array is */

   void p__square__2 (ccg_a1 * _return_, ccg_a1 * x)
   {
   /* 9:       Result : Int_Array; */
   /* 10:    begin */
   /* 11:       for J in X'Range loop */
   /* 12:          Result (J) := X (J) ** 2; */
     int ccg_v2;
     int ccg_v3;
     int ccg_v4;
     int ccg_v5;
     int ccg_v6;
     int ccg_v7;
     int ccg_v8;
     int ccg_v9;
     int ccg_v10;
     int ccg_v11;

     ccg_v2 = (*x)[0];
     ccg_v3 = (*x)[1];
     ccg_v4 = (*x)[2];
     ccg_v5 = (*x)[3];
     ccg_v6 = (*x)[4];
     ccg_v7 = (*x)[5];
     ccg_v8 = (*x)[6];
     ccg_v9 = (*x)[7];
     ccg_v10 = (*x)[8];
     ccg_v11 = (*x)[9];
   /* 13:       end loop; */
   /* 15:       return Result; */
     (*_return_)[0] = ccg_v2 * ccg_v2;
     (*_return_)[1] = ccg_v3 * ccg_v3;
     (*_return_)[2] = ccg_v4 * ccg_v4;
     (*_return_)[3] = ccg_v5 * ccg_v5;
     (*_return_)[4] = ccg_v6 * ccg_v6;
     (*_return_)[5] = ccg_v7 * ccg_v7;
     (*_return_)[6] = ccg_v8 * ccg_v8;
     (*_return_)[7] = ccg_v9 * ccg_v9;
     (*_return_)[8] = ccg_v10 * ccg_v10;
     (*_return_)[9] = ccg_v11 * ccg_v11;
     return;
   }
   /* 16:    end Square; */
   /* 18: end P; */

To better understand this example, note the following:

* CCG originally translates Ada into LLVM IR, as described above.  This IR,
  like assembly language, has gotos and labels. CCG attempts to create a
  nested set of :code:`if`/:code:`then`/:code:`else if`/:code:`else` blocks
  from this IR that reconstructs a hierarchical view of each
  subprogram. This set is semantically equivalent to the original code, but
  doesn't always directly correspond to the way the subprogram was written
  in Ada.

* This version of CCG represents loops as explicit branches, labels, and
  tests.

* When practical, CCG uses the same name for a local variable in the C
  output as you used in your Ada code.

* CCG uses names of the form :code:`ccg_v<n>` for any needed temporary
  variable (e.g., subexpressions used more than once).

* Optimized code may be very different from unoptimized code due to such
  optimizations as loop unrolling (shown here) and it may be much harder
  for CCG to relate expressions to named variables in your program.

Complex Code Generation Example
===============================

Now let's look at a situation where CCG is translating a construct for
which there's no equivalent in C, in this case a reference to a
discriminated record. This is the Ada code:

.. code-block:: ada

   package Discrec is

      subtype Our_Length is Integer range 1..20;
      type R (Length : Our_Length) is record
         S1 : String (1 .. Length);
         S2 : String (1 .. Length);
      end record;

      type Ptr is access all R;
      function First_Char (P : Ptr) return Character is (P.S2 (P.S2'First));

      Rr: R (10);

   end Discrec;

When run as ``c-gcc -c -gnatp discrec.ads``, CCG produces the following:

.. code-block:: c

   #include <string.h>
   #include <stdlib.h>

   typedef struct discrec__r discrec__r;
   typedef struct discrec__TrrS discrec__TrrS;
   typedef char ccg_a1[10];
   struct discrec__TrrS
   {
     int length;
     ccg_a1 s1;
     ccg_a1 s2;
   } __attribute__ ((packed));

   typedef struct discrec__r_I discrec__r_I;
   struct discrec__r_I
   {
     int length;
   } __attribute__ ((packed));

   typedef char ccg_a2[];

   void discrec__rIP (discrec__r *, int);
   char discrec__first_char (discrec__r *);
   void discrec___elabs (void);
   short discrec_E = 0;

   inline void discrec__rIP (discrec__r * _init, int length)
   {
     ((discrec__r_I *) _init)->length = length;
     return;
   }

   discrec__TrrS discrec__rr;

   inline char discrec__first_char (discrec__r * p)
   {
     return *((char *) (ccg_a2 *) &((char *) p)[((unsigned int) ((32 + 8 * ((discrec__r_I *) p)->length) + 7) / 8U)]);
   }

   void discrec___elabs (void)
   {
     discrec__rIP ((discrec__r *) &discrec__rr, 10);
     return;
   }

When run as ``c-gcc -c -gnatp -emit-header discrec.ads``, CCG produces the
following :file:`discrec.h`:

.. code-block:: c

   #ifndef DISCREC_ADS_H
   #define DISCREC_ADS_H

   typedef struct discrec__r discrec__r;
   struct discrec__r
   {
     char dummy_for_null_recordC;
   };

   typedef struct discrec__TrrS discrec__TrrS;
   typedef char ccg_a1[10];
   struct discrec__TrrS
   {
     int length;
     ccg_a1 s1;
     ccg_a1 s2;
   } __attribute__ ((packed));


   extern void discrec__rIP (discrec__r *, int);
   extern char discrec__first_char (discrec__r *);
   extern void discrec___elabs (void);
   extern short discrec_E;
   extern discrec__TrrS discrec__rr;

   #endif /* DISCREC_ADS_H*/

When run as ``c-gcc -c -gnatp -O2 discrec.ads``, it produces:

.. code-block:: c

   #include <string.h>
   #include <stdlib.h>

   typedef struct discrec__r discrec__r;
   typedef struct discrec__TrrS discrec__TrrS;
   typedef char ccg_a1[10];
   struct discrec__TrrS
   {
     int length;
     ccg_a1 s1;
     ccg_a1 s2;
   } __attribute__ ((packed));


   void discrec__rIP (discrec__r *, int);
   char discrec__first_char (discrec__r *);
   void discrec___elabs (void);
   short discrec_E = 0;

   inline void discrec__rIP (discrec__r * _init, int length)
   {
     *(int *) _init = length;
     return;
   }

   discrec__TrrS discrec__rr;

   inline char discrec__first_char (discrec__r * p)
   {
     return ((char *) p)[(((int) ((unsigned int) *(int *) p + 4U)) & 536870911)];
   }


   void discrec___elabs (void)
   {
     discrec__rr.length = 10;
     return;
   }

To better understand this example, note the following:

* CCG generates a typedef for each array and struct that it encounters. For
  arrays, it uses names of the form :code:`ccg_a<n>`.

* C has nothing that directly corresponds to a variable-sized discriminated
  record, so CCG creates:

  * a struct corresponding to the actual type, which is allowed to be
    incomplete since nothing can ever be of that type

  * a struct corresponding to the fixed initial part of the record,
    including the discriminant (but only the discriminant in this example).

  * a struct corresponding to each fixed-size instance of the record

* The procedure :code:`discrec__rIP` is an initialization procedure for
  each instance of the record type (:code:`R`).

* The procedure :code:`discrec___elabs` is an elaboration procedure for the
  spec of the package, which performs any needed dynamic initialization for
  the package, which in this case initializes the record :code:`Rr`.  An
  elaboration procedure for the body, if needed, is named
  :code:`discrec___elabb`. Any such procedures are called from the binder
  file, which is described in :ref:`Calling and Using CCG`.

* CCG generates significant pointer arithmetic to access the field at a
  variable position and uses pointer conversions between the structs it
  created for the record type and the first part of the record.

* The optimized version does less conversions, but has a peculiar logical
  ``and`` operation that's an artifact of the way offset computations are
  done within a record.

Type and Object Layout
======================

CCG determines the layout of arrays and records, translates these objects
into C arrays and structs, and knows how to compute the offset of each
element of an Ada array and each field of an Ada record. It's the
responsibility of the C compiler to compute the offset of the corresponding
element or field of the C array or struct.  These computations should
agree.

For the most part, CCG generates C code that mimics the behavior of the Ada
code and converts Ada array references into C array references and likewise
for field references.  For example, consider:

.. code-block:: ada

   package Array_Record is
      type R is record
         F1, F2 : Integer;
      end record;
      type Arr is array (1 .. 10) of R;
      function Get (A : Arr; J : Integer) return Integer is
         (A (J).F2);
   end Array_Record;

When compiled with ``-gnatp``, this produces:

.. code-block:: c

   #include <string.h>
   #include <stdlib.h>

   typedef struct array_record__r array_record__r;
   struct array_record__r
   {
     int f1;
     int f2;
   };

   typedef array_record__r ccg_a1[10];

   int array_record__get (ccg_a1 *, int);
   short array_record_E = 0;

   inline int array_record__get (ccg_a1 * a, int j)
   {
     return (*a)[j - 1].f2;
   }

Because CCG translated the Ada field and array references into the
corresponding C field and array references, that code will operate
correctly even if the way CCG lays out arrays and records disagrees with
the way your target C compiler does.  In simple Ada code, written at an
equivalent semantic level to C, this will usually be the case.

But it's not always the case. For example, if you use the :code:`'Position`
attribute:

.. code-block:: ada

   package Record_Pos is
      type R is record
         F1, F2 : Integer;
      end record;
      function Get (RR : R; J : Integer) return Integer is
        (RR.F2'Position);
   end Record_Pos;

This becomes:

.. code-block:: c

   #include <string.h>
   #include <stdlib.h>

   typedef struct record_pos__r record_pos__r;
   struct record_pos__r
   {
     int f1;
     int f2;
   };


  int record_pos__get (record_pos__r, int);
  short record_pos_E = 0;

   inline int record_pos__get (record_pos__r rr, int j)
   {
     return 4;
   }

Here, CCG knows that the offset of field :code:`F2` is four bytes from the
beginning of record :code:`R`. If you were to then add that value to the
value of :code:`'Address` of an object of type :code:`R` and expect that to
point to the value of field :code:`F2`, you're assuming your target C
compiler lays out :code:`struct record_pos_r` such that field :code:`f2` is
four bytes from the beginning of the struct. For this assumption to be
valid in general, you need to be sure that CCG knows how your target C
compiler lays out structures.

There can be other cases, such as when using other attributes or having
more complex layouts, where it's also important that CCG's knowlege of your
target compiler is correct. See, for example, the discussions in
:ref:`Records Bitfields and Packing`.

You can specify the alignments of basic types by providing an LLVM Data
Layout String. See :ref:`LLVM Data Layout String`. For composite types,
arrays and records, CCG makes the following assumptions about the way
your C compiler lays out and aligns data:

* array elements are aligned according to the alignment of their types.

  This means that if the size of an array element isn't a multiple of its
  alignment (which is unusual), there will be padding bytes between
  consecutive elements of the array

* the alignment of an array is equal to the alignment of an element of
  the array

* when a struct that isn't marked ``packed`` is laid out, the position of
  each field relative to the start of the struct is a multiple of that
  field's alignment, adding padding bytes as necessary

* when a packed struct is laid out, fields are laid out in consecutive
  bytes, with no padding

* the alignment of a struct is the highest alignment of any of its fields
  if it's not marked ``packed`` and one byte if it is

* an object is aligned according to the alignment of its type

If one or more of these aren't the case for your target C compiler, please
contact AdaCore support.

.. _Records Bitfields and Packing:

Records, Bitfields, and Packing
===============================

Ada allows more precise specifications of record layouts than C does. In
Ada, we can specify whether a record is packed or not or we can provide a
detailed representation of the location of each field. In C, we can specify
the width of each field (e.g., a bitfield), but not its position: the only
way to force a specific layout is to add explicit padding fields. CCG uses
padding to lay out records with record representation clauses.

For example, let's consider the following Ada:

.. code-block:: ada

  package Recrep is
      type R is record
         F1, F2 : Character;
      end record;
      for R use record
         F1 at 0 range 0 .. 7;
         F2 at 2 range 0 .. 7;
      end record;

      RR : R;
   end Recrep;

CCG generates the following in :file:`recrep.h`:

.. code-block:: c

   #ifndef RECREP_ADS_H
   #define RECREP_ADS_H

   typedef struct recrep__r recrep__r;
   struct recrep__r
   {
     unsigned char f1;
     char ccg_pad_1;
     unsigned char f2;
   };

   extern short recrep_E;
   extern recrep__r recrep__rr;

   #endif /* RECREP_ADS_H*/

You can see that CCG generated a padding field, named :code:`ccg_pad_1`, to
provide the needed spacing between the fields :code:`F1` and :code:`F2` in
the Ada record.

However, CCG doesn't use C bitfields when translating Ada records with
small-sized fields.  Consider:

.. code-block:: ada

  package Bitrec is
      type R is record
         B1, B2, B3 : Boolean;
         J : Character;
      end record;
      for R use record
         B1 at 1 range 0 .. 0;
         B2 at 1 range 1 .. 1;
         B3 at 1 range 2 .. 2;
         J  at 0 range 0 .. 7;
      end record;

      type Ptr is access all R;

      function Get (P : Ptr) return Character is
         (if P.B2 then P.J else ' ');

   end Bitrec;

CCG, when invoked as ``c-gcc -gnatp -O2 bitrec.ads``, produces:

.. code-block:: c

   #include <string.h>
   #include <stdlib.h>

   typedef struct bitrec__r bitrec__r;
   struct bitrec__r
   {
     unsigned char j;
     char ccg_bits_1;
   };

   char bitrec__get (bitrec__r *);
   short bitrec_E = 0;

   inline char bitrec__get (bitrec__r * p)
   {
     if ((char) (p->ccg_bits_1 & 2) != 0)
      return p->j;

     return 32;
  }

In this case, CCG created a field, named :code:`ccg_bits_1`, that contains
all the bitfields used in this record. The other field, :code:`j`,
corresponds to the field :code:`J` in the original source, which was
positioned in front of the bits by the record representation clause.

Most C compilers support both packed and non-packed records, with the
default being unpacked. CCG originally lays out all records as packed and
adds any needed padding fields. However, it checks whether laying out the
record as unpacked will produce the desired field placement (which is the
case when you don't specify any representation attributes) and generates an
unpacked struct if so. If you've specified that your C compiler doesn't
support packing (see ``packed-mechanism`` in
:ref:`Target Compiler Parameters` for more details), CCG will issue an
error message if your program won't execute correctly without that support.

You can see how that works in this case:

.. code-block:: ada

   package Packrec is
      type R1 is record
         F1 : Integer;
         F2, F3, F4, F5 : Character;
      end record with Pack;

      type R2 is record
         F1 : Character;
         F2 : Integer;
         F3, F4, F5 : Character;
      end record with Pack;

      RR1 : R1;
      RR2 : R2;
   end Packrec;

CCG generates the following in :file:`packrec.h`:

.. code-block:: c

   #ifndef PACKREC_ADS_H
   #define PACKREC_ADS_H

   typedef struct packrec__r1 packrec__r1;
   struct packrec__r1
   {
     int f1;
     unsigned char f2;
     unsigned char f3;
     unsigned char f4;
     unsigned char f5;
   };

   typedef struct packrec__r2 packrec__r2;
   struct packrec__r2
   {
     unsigned char f1;
     int f2;
     unsigned char f3;
     unsigned char f4;
     unsigned char f5;
   } __attribute__ ((packed));

   extern short packrec_E;
   extern packrec__r1 packrec__rr1;
   extern packrec__r2 packrec__rr2;

   #endif /* PACKREC_ADS_H*/

Even though both records were specified as packed in the Ada source, the
struct corresponding to the first record will have all fields at the same
position whether packed or not, so CCG only specifies :code:`packed` for
the second record, where the position is different between the packed and
unpacked cases.

When CCG produces a packed record, it's possible that your C
compiler may produce warnings like the following:

.. code-block:: text

   pkg1.c:32:20: warning: taking address of packed member of 'struct pkg1__register_PAD_0_' may result in an unaligned pointer value [-Waddress-of-packed-member]
      32 |   ccg_v3 = (int *) &reg_val_.DATA.ccg_bits_0;

CCG only generates code like this when it knows that the alignment is such
that the pointer will, in fact, be properly aligned, but some C compilers
will produce the warnings anyway. In most cases, you can silence the
warning with the ``-Wno-address-of-packed-member`` switch (or the
equivalent for your C compiler), as hinted by the warning message.
