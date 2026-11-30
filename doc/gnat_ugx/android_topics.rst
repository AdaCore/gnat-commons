.. index:: Android Topics

.. _Android_Topics:

==============
Android Topics
==============

This appendix describes topics that are specific to GNAT for
Android.


.. _Building_an_Android_Application:

Building an Android Application
===============================

To use GNAT Pro for Android the environment variable
``ANDROID_SYSROOT`` needs to be set to the path containing your
NDK. Please refer to your Android distribution on how to obtain a NDK
corresponding to your target; in the context of Android 10, 11 and 14,
GNAT supports NDK ``r26d``.

``ANDROID_API_LEVEL`` needs also to be set; in the case of Android 10,
this would be ``ANDROID_API_LEVEL=29``.

Once these variables are set, you can build an application. A first
step would be to build the basic Hello World example on
aarch64-android, without any dependency on java libraries. To do so,
you can invoke gprbuild with the following options:

::

  $ gprbuild --target=aarch64-android hello.adb


This will generate an executable whose name is ``hello``; you may now
copy it on target and execute it.

To integrate with java libraries and applications, you would then need
to use AJIS and JNI; to get started, refer to AJIS User's Guide
available in your GNAT Pro installation at
:file:`share/doc/ajis/html/ADKA.html`. This guide will allow you to use
Android Studio to produce an application as an Android package (APK).

.. _Debugging_an_Application_on_Android:

Debugging an Application on Android
===================================

This section describes the steps needed to run GNAT Pro's debugger
for Android, which involve these tools:

GDBServer
  A debugging server on target, which provides a low-level interface
  to control the debugged program.

GDB
  The debugger itself, run on the host; it connects to GDBserver and
  allows the user to control the debugged program through a command-line
  interface.

GNAT Studio and VS Code
  The IDEs, which provide graphical front-ends for *gdb*.

If your target device is directly connected to your development host
over USB, then ADKA provides a debug interface that takes care of
setting the connection up. Refer to
:file:`share/doc/ajis/html/ADKA.html` for more details. If you are not in
that situation, then the connection needs to be set up manually.

To do so, you first need to copy *gdbserver* on target. On
Android, a typical location for it would be :file:`/data/local`; you
can use ADB to copy it there. Note that you need to have root
access to be able to copy files to the target file system. So you
would typically run these commands:

::

   $ adb devices
   $ adb root
   $ adb push /hostpath/to/aarch64-linux-android-gdbserver /data/local/aarch64-linux-android-gdbserver

*gdbserver* also needs to be able to communicate with gdb on the
host. This can be done by forwarding a debug port through ADB. Using
port 8888 as an example:

::

   $ adb forward tcp:8888 tcp:8888

You may then launch your application on target. Android provides
several ways to install and run an APK; here is one, using ADB again,
with the example :file:`MyAdaApplication` provided with AJIS.

::

   $ adb uninstall com.example.myadaapplication
   $ adb install /hostdir/app-debug.apk
   $ adb shell monkey -p com.example.myadaapplication --pct-syskeys 0 -c android.intent.category.LAUNCHER 1

You may then get the PID of the running application and attach
gdbserver to it:

::

   $  adb shell ps | grep com.example.myadaapplication
   u0_a96        2472   249 5399544 135308 ep_poll             0 S com.example.myadaapplication
   $ export MYPID=2472
   $ adb shell /data/local/aarch64-linux-android-gdbserver --once :8888 --attach ${MYPID}
   [... gdbserver warnings about signal handlers ...]
   Attached; pid = 2472
   Listening on port 8888


Your application is now suspended, waiting for a debugger to attach to it.
You can now start *gdb* with the command:
``Debug`` => ``Initialize`` => ``no main file``.
Alternatively, you can run the debugger from the command line.

You are now ready to connect the debugger to the GDB server:

::

  (gdb) target remote myboard:8888

Once the debugger is connected to the GDB server, you can debug your
program as usual (insert breakpoints, inspect variables and memory,
etc). Since your application has already started, use "continue" to
resume the program's execution, rather than "run". Below is an example
of a debugging session for :file:`MyAdaApplication`, where the user
sets a breakpoint at line 15 of :file:`ada_hello.adb`:, then resumes
their program until reaching that breakpoint:

::

  (gdb) target remote myboard:8888
     ...
  (gdb) break ada_hello.adb:15
     ...
  (gdb) continue
     ...

Note that the debugger needs access to the exact shared libraries
being used by your program. By default, the debugger automatically
downloads a copy of each shared library the program uses from the
target. It is recommended to keep the default, as this ensures that
the debugger's knowledge of the shared libraries exactly matches the
libraries actually installed on the target, which is crucial. However,
if you are debugging on a target with a slow connection, the download
may be taking long enough that you would prefer to maintain a copy of
the target system's shared library on the host (the sysroot described
above), and then tell the debugger to use your sysroot instead. For
this, before connecting to *gdbserver*, use the following debugger
command, replacing :file:`/PATH/TO/SYSROOT` with the path where the
sysroot is located on the host):

::

  (gdb) set sysroot /PATH/TO/SYSROOT
     ...


For further information about the debugger or the GDB server, please
refer to the :title:`GDB User's Manual`.
You may also refer to :title:`GNAT Studio's User's Guide` and
:title:`the Ada & SPARK code extension for VS Code User's Guide`
to know more about how to drive *gdb* from one of these IDEs.
