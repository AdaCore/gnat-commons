------------------------------------------------------------------------------
--                                                                          --
--                         GNAT COMPILER COMPONENTS                         --
--                                                                          --
--                       S Y S T E M . T H R E A D S                        --
--                                                                          --
--                                 S p e c                                  --
--                                                                          --
--          Copyright (C) 1992-2025, Free Software Foundation, Inc.         --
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

--  Provides the facilities to register a foreign thread and its secondary
--  stack with the runtime. To use this package, you need to create a secondary
--  stack on the heap or stack by declaring a new System.Secondary_Stack.
--  SS_Stack object with the desired stack size. You then call
--  Thread_Body_Enter with a pointer to this secondary stack. On thread
--  termination, call Thread_Body_Leave.
--
--  This package also provides the __gnat_get_secondary_stack function for
--  runtimes that contain this package. This is done since we can only include
--  this symbol once in the libgnat library.

--  Note: This package is for the Light runtime where the platform supports
--  thread local storage.

pragma Restrictions (No_Elaboration_Code);
--  We want to guarantee the absence of elaboration code because the binder
--  does not handle references to this package.

with System.Secondary_Stack;

package System.Threads is

   package SST renames System.Secondary_Stack;

   --------------------------
   -- Thread Body Handling --
   --------------------------

   --  The subprograms in this section are called from the process body
   --  wrapper in the APEX process registration package.

   procedure Thread_Body_Enter (Sec_Stack_Ptr : SST.SS_Stack_Ptr);
   --  Enter thread body

   procedure Thread_Body_Leave;
   --  Leave thread body (normally)

end System.Threads;
