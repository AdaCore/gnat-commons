------------------------------------------------------------------------------
--                                                                          --
--                  GNAT RUN-TIME LIBRARY (GNARL) COMPONENTS                --
--                                                                          --
--                  S Y S T E M . T A S K I N G . D E B U G                 --
--                                                                          --
--                                  B o d y                                 --
--                                                                          --
--          Copyright (C) 2011-2026, Free Software Foundation, Inc.         --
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
-- GNARL was developed by the GNARL team at Florida State University.       --
-- Extensive contributions were provided by Ada Core Technologies, Inc.     --
--                                                                          --
------------------------------------------------------------------------------

with System.Atomic_Primitives;
with System.BB.Parameters;

--  This package encapsulates all direct interfaces to task debugging services
--  that are needed by gdb with gnat mode.

--  Note : This file *must* be compiled with debugging information

package body System.Tasking.Debug is

   use System.Atomic_Primitives;

   First_Task : aliased Task_Id := null
   with Atomic;
   --  Head of known tasks list

   Last_Task : aliased Task_Id := null
   with Atomic;
   --  Simply linked list of known tasks visible from GDB.  Tasks are always
   --  appended. The link is made with the Activation_Link component.

   pragma Warnings (Off);
   --  Suppress warnings about intrinsic binding type mismatch on parameter 3.
   --  The compiler checks that the first three arguments match the C form:
   --     type *ptr, type *expected, type desired
   --  but we represent the first two pointer arguments using System.Address

   function Atomic_Compare_Exchange_Task_Id
     (Ptr           : Address;
      Expected      : Address;
      Desired       : Task_Id;
      Weak          : Boolean := False;
      Success_Model : Mem_Model := Seq_Cst;
      Failure_Model : Mem_Model := Seq_Cst) return Boolean
   with
     Import,
     Convention    => Intrinsic,
     External_Name => "__atomic_compare_exchange_n";

   function Atomic_Load_Task_Id
     (Ptr : Address; Model : Mem_Model := Seq_Cst) return Task_Id
   with Import, Convention => Intrinsic, External_Name => "__atomic_load_n";

   pragma Warnings (On);

   -----------------
   -- Add_Task_Id --
   -----------------

   procedure Add_Task_Id (T : Task_Id) is
      Expected : aliased Task_Id
      with Volatile;

      Cached_Last_Task : Task_Id;
      Cached_Next      : Task_Id;

      Unused : Boolean;
   begin
      pragma Assert (T.Common.Activation_Link = null);

      --  Avoid atomics on single processor runtimes, since they may not be
      --  available on some targets.

      if System.BB.Parameters.Multiprocessor then

         --  This procedure may be called from multiple CPUs on at the same
         --  time on multiprocessor runtimes, so accesses to First_Task and
         --  Last_Task would be vulnerable to race conditions.
         --
         --  We do not use a protected object to protect First_Task and
         --  Last_Task since this procedure is called before the task is fully
         --  initialized. Instead, a lock-free loop with atomic compare and
         --  exchange is used to protect against data races.

         --  First, handle the case where Last_Task is null (list is empty).

         if Last_Task = null then
            Expected := null;

            --  Try to change Last_Task from null to T.
            --
            --  If this succeeds, then we successfully added T as the first
            --  task in the list, in which case we have exclusive access to
            --  set First_Task.
            --
            --  If this fails, then another CPU beat us to it, in which case
            --  fall through below to try to append to that list instead.

            if Atomic_Compare_Exchange_Task_Id
                 (Ptr      => Last_Task'Address,
                  Expected => Expected'Address,
                  Desired  => T)
            then
               First_Task := T;
               return;
            end if;
         end if;

         --  Append to the list using a "helpable append" protocol

         Append_Loop : loop
            Cached_Last_Task := Last_Task;

            Cached_Next :=
              Atomic_Load_Task_Id
                (Cached_Last_Task.Common.Activation_Link'Address);

            if Cached_Next /= null then

               --  Case when Last_Task is not accurate (another CPU appended a
               --  task, but didn't update Last_Task yet).
               --
               --  Try to help by updating Last_Task to the next task, then
               --  restart the loop to try our append again. This allows this
               --  CPU to make progress without needing to wait on the other
               --  CPU to update Last_Task.

               Expected := Cached_Last_Task;

               Unused :=
                 Atomic_Compare_Exchange_Task_Id
                   (Ptr      => Last_Task'Address,
                    Expected => Expected'Address,
                    Desired  => Cached_Next);

            else
               --  Case when Last_Task is accurate.
               --
               --  Attempt to link Last_Task to T.
               --
               --  This fails if another CPU beats us to it, so restart the
               --  loop to try again.

               Expected := null;

               if Atomic_Compare_Exchange_Task_Id
                    (Ptr      =>
                       Cached_Last_Task.Common.Activation_Link'Address,
                     Expected => Expected'Address,
                     Desired  => T)
               then

                  --  T has now been successfully appended to Last_Task, now
                  --  try to update Last_Task.
                  --
                  --  If this fails, then another CPU has already helped us, so
                  --  there's nothing more for us to do here.

                  Expected := Cached_Last_Task;

                  Unused :=
                    Atomic_Compare_Exchange_Task_Id
                      (Ptr      => Last_Task'Address,
                       Expected => Expected'Address,
                       Desired  => T);

                  exit Append_Loop;
               end if;
            end if;
         end loop Append_Loop;

      else
         --  Simpler case for single processor runtimes

         if Last_Task /= null then
            Last_Task.Common.Activation_Link := T;
         else
            First_Task := T;
         end if;

         Last_Task := T;
      end if;
   end Add_Task_Id;

end System.Tasking.Debug;
