------------------------------------------------------------------------------
--                                                                          --
--                         GNAT COMPILER COMPONENTS                         --
--                                                                          --
--                       S Y S T E M . T H R E A D S                        --
--                                                                          --
--                                 B o d y                                  --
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

--  This is the Light version of this package

pragma Restrictions (No_Tasking);
--  The Light version of this package is intended only for programs which do
--  not use Ada tasking. This restriction ensures that this will be checked by
--  the binder.

package body System.Threads is

   use System.Secondary_Stack;

   My_Secondary_Stack : aliased SST.SS_Stack_Ptr := null
     with Thread_Local_Storage;
   --  Pointer to the current thread's secondary stack

   function Get_Sec_Stack return SST.SS_Stack_Ptr
     with Export, Convention => C,
          External_Name => "__gnat_get_secondary_stack";
   --  Return the secondary stack for the current thread

   -------------------
   -- Get_Sec_Stack --
   -------------------

   function  Get_Sec_Stack return SST.SS_Stack_Ptr is
   begin
      --  If the pointer to the secondary stack is null then a stack has not
      --  been allocated to the main environment task. A call to SS_Init will
      --  assign the binder generated stack to the task and initialize it.
      --  Secondary stacks for foreign threads are assigned explicitly through
      --  the Thread_Body_Enter procedure below.

      if My_Secondary_Stack = null then
         SS_Init (My_Secondary_Stack);
      end if;

      return My_Secondary_Stack;
   end Get_Sec_Stack;

   -----------------------
   -- Thread_Body_Enter --
   -----------------------

   procedure Thread_Body_Enter (Sec_Stack_Ptr : SST.SS_Stack_Ptr) is
   begin
      My_Secondary_Stack := Sec_Stack_Ptr;
      SS_Init (My_Secondary_Stack);
   end Thread_Body_Enter;

   -----------------------
   -- Thread_Body_Leave --
   -----------------------

   procedure Thread_Body_Leave is
   begin
      --  No action for this target

      null;
   end Thread_Body_Leave;

end System.Threads;
