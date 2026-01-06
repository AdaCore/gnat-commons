------------------------------------------------------------------------------
--                                                                          --
--                         GNAT COMPILER COMPONENTS                         --
--                                                                          --
--                  S Y S T E M . O S _ C O N S T A N T S                   --
--                                                                          --
--                                 S p e c                                  --
--                                                                          --
--          Copyright (C) 2000-2026, Free Software Foundation, Inc.         --
--                                                                          --
-- GNAT is free software;  you can  redistribute it  and/or modify it under --
-- terms of the  GNU General Public License as published  by the Free Soft- --
-- ware  Foundation;  either version 3,  or (at your option) any later ver- --
-- sion.  GNAT is distributed in the hope that it will be useful, but WITH- --
-- OUT ANY WARRANTY;  without even the  implied warranty of MERCHANTABILITY --
-- or FITNESS FOR A PARTICULAR PURPOSE.                                     --
--                                                                          --
-- As a special exception under Section 7 of GPL version 3, you are granted --
-- additional permissions described in the GCC Runtime Library Exception,   --
-- version 3.1, as published by the Free Software Foundation.               --
--                                                                          --
-- You should have received a copy of the GNU General Public License and    --
-- a copy of the GCC Runtime Library Exception along with this program;     --
-- see the files COPYING3 and COPYING.RUNTIME respectively.  If not, see    --
-- <http://www.gnu.org/licenses/>.                                          --
--                                                                          --
-- GNAT was originally developed  by the GNAT team at  New York University. --
-- Extensive contributions were provided by Ada Core Technologies Inc.      --
--                                                                          --
------------------------------------------------------------------------------

pragma Style_Checks ("N");
--  Disable style checks

--  This package provides target dependent definitions of constant for use
--  by the GNAT runtime library. This package should not be directly with'd
--  by an application program.

package System.OS_Constants is

   pragma Pure;

   ------------------
   -- Errno values --
   ------------------

   --  The following constants are defined from <errno.h>

   EAGAIN                        : constant := 11;          --  Try again
   ENOENT                        : constant := 2;           --  File not found
   ENOMEM                        : constant := 12;          --  Out of memory
   EACCES                        : constant := 13;          --  Permission denied
   EADDRINUSE                    : constant := 248;         --  Address already in use
   EADDRNOTAVAIL                 : constant := 249;         --  Cannot assign address
   EAFNOSUPPORT                  : constant := 247;         --  Addr family not supported
   EALREADY                      : constant := 237;         --  Operation in progress
   EBADF                         : constant := 9;           --  Bad file descriptor
   ECONNABORTED                  : constant := 253;         --  Connection aborted
   ECONNREFUSED                  : constant := 261;         --  Connection refused
   ECONNRESET                    : constant := 254;         --  Connection reset by peer
   EDESTADDRREQ                  : constant := 239;         --  Destination addr required
   EFAULT                        : constant := 14;          --  Bad address
   EHOSTDOWN                     : constant := 264;         --  Host is down
   EHOSTUNREACH                  : constant := 265;         --  No route to host
   EINPROGRESS                   : constant := 236;         --  Operation now in progress
   EINTR                         : constant := 4;           --  Interrupted system call
   EINVAL                        : constant := 22;          --  Invalid argument
   EIO                           : constant := 5;           --  Input output error
   EISCONN                       : constant := 256;         --  Socket already connected
   ELOOP                         : constant := 90;          --  Too many symbolic links
   EMFILE                        : constant := 24;          --  Too many open files
   EMSGSIZE                      : constant := 240;         --  Message too long
   ENAMETOOLONG                  : constant := 78;          --  Name too long
   ENETDOWN                      : constant := 250;         --  Network is down
   ENETRESET                     : constant := 252;         --  Disconn. on network reset
   ENETUNREACH                   : constant := 251;         --  Network is unreachable
   ENOBUFS                       : constant := 255;         --  No buffer space available
   ENOPROTOOPT                   : constant := 242;         --  Protocol not available
   ENOTCONN                      : constant := 257;         --  Socket not connected
   ENOTSOCK                      : constant := 238;         --  Operation on non socket
   EOPNOTSUPP                    : constant := 103;         --  Operation not supported
   EPIPE                         : constant := 32;          --  Broken pipe
   EPFNOSUPPORT                  : constant := 246;         --  Unknown protocol family
   EPROTONOSUPPORT               : constant := 243;         --  Unknown protocol
   EPROTOTYPE                    : constant := 241;         --  Unknown protocol type
   ERANGE                        : constant := 34;          --  Result too large
   ESHUTDOWN                     : constant := 258;         --  Cannot send once shutdown
   ESOCKTNOSUPPORT               : constant := 244;         --  Socket type not supported
   ETIMEDOUT                     : constant := 260;         --  Connection timed out
   ETOOMANYREFS                  : constant := 259;         --  Too many references
   EWOULDBLOCK                   : constant := 11;          --  Operation would block
   E2BIG                         : constant := 7;           --  Argument list too long
   EILSEQ                        : constant := 88;          --  Illegal byte sequence

   ----------------------
   -- Type definitions --
   ----------------------

   --  Sizes (in bytes) of the components of struct timeval
   SIZEOF_tv_sec                 : constant := 8;           --  tv_sec
   SIZEOF_tv_usec                : constant := 4;           --  tv_usec

   --  Maximum allowed value for tv_sec
   MAX_tv_sec                    : constant := 2 ** (SIZEOF_tv_sec * 8 - 1) - 1;
   --  Sizes (in bytes) of the components of struct timespec.
   --  The tv_sec field is the same as in struct timeval.
   SIZEOF_tv_nsec                : constant := 8;           --  tv_nsec

   SIZEOF_sigset                 : constant := 8;           --  sigset

   ---------------------
   -- Threads support --
   ---------------------

   --  Clock identifier definitions

   CLOCK_REALTIME                : constant := 0;           --  System realtime clock
   CLOCK_MONOTONIC               : constant := 2;           --  System monotonic clock
   CLOCK_THREAD_CPUTIME_ID       : constant := 4;           --  Thread CPU clock
   CLOCK_RT_Ada                  : constant := CLOCK_MONOTONIC;

   --  Sizes of pthread data types

   PTHREAD_SIZE                  : constant := 4;           --  pthread_t
   PTHREAD_ATTR_SIZE             : constant := 104;         --  pthread_attr_t
   PTHREAD_MUTEXATTR_SIZE        : constant := 32;          --  pthread_mutexattr_t
   PTHREAD_MUTEX_SIZE            : constant := 8;           --  pthread_mutex_t
   PTHREAD_CONDATTR_SIZE         : constant := 32;          --  pthread_condattr_t
   PTHREAD_COND_SIZE             : constant := 8;           --  pthread_cond_t
   PTHREAD_RWLOCKATTR_SIZE       : constant := 32;          --  pthread_rwlockattr_t
   PTHREAD_RWLOCK_SIZE           : constant := 8;           --  pthread_rwlock_t
   PTHREAD_ONCE_SIZE             : constant := 12;          --  pthread_once_t

end System.OS_Constants;
