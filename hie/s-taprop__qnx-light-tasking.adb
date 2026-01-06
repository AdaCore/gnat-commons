------------------------------------------------------------------------------
--                                                                          --
--                 GNAT RUN-TIME LIBRARY (GNARL) COMPONENTS                 --
--                                                                          --
--     S Y S T E M . T A S K _ P R I M I T I V E S . O P E R A T I O N S    --
--                                                                          --
--                                  B o d y                                 --
--                                                                          --
--          Copyright (C) 1992-2026, Free Software Foundation, Inc.         --
--                                                                          --
-- GNARL is free software; you can  redistribute it  and/or modify it under --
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

--  This is a QNX/Neutrino version of this package

--  This package contains all the GNULL primitives that interface directly with
--  the underlying OS.

--  Note: this file can only be used for POSIX compliant systems that implement
--  SCHED_FIFO and Ceiling Locking correctly.

--  For configurations where SCHED_FIFO and priority ceiling are not a
--  requirement, this file can also be used (e.g AiX threads)

with Ada.Unchecked_Conversion;
with Interfaces;
with Interfaces.C;
with System.C_Time;       use System.C_Time;
with System.OS_Constants;
with System.OS_Interface; use System.OS_Interface;
with System.Tasking;      use System.Tasking;
with System.Tasking.Debug;

package body System.Task_Primitives.Operations is

   use type Interfaces.C.int;

   type RTS_Lock_Ptr is not null access all System.OS_Locks.RTS_Lock;

   Default_Signal_Mask : aliased sigset_t;
   --  Default signal mask, used to restore signal mask after thread creation

   Default_Signal_Mask_Initialized : Boolean := False;
   --  Allow to not enable default signals if the default signal mask failed to
   --  initialize.

   procedure Disable_Signals;
   --  Disable signals before calling pthread_create to avoid a potential
   --  memory leak on QNX.

   procedure Enable_Signals;
   --  Enable signals after pthread_create and in the created task. Since the
   --  created task inherits the disabled signals from the parent they have to
   --  be enabled for each task separately.

   function To_Address is
     new Ada.Unchecked_Conversion (Task_Id, System.Address);

   function pthread_condattr_setclock
     (attr : access pthread_condattr_t;
      id   : Interfaces.C.int) return Interfaces.C.int;
   pragma Import (C, pthread_condattr_setclock, "pthread_condattr_setclock");

   function Init_Mutex (L : RTS_Lock_Ptr; Prio : Any_Priority) return int;
   --  Initialize the mutex L. If Ceiling_Support is True, then set the ceiling
   --  to Prio. Returns 0 for success, or ENOMEM for out-of-memory.

   package Specific is

      procedure Initialize;
      pragma Inline (Initialize);
      --  Initialize various data needed by this package

      procedure Set (Self_Id : Task_Id);
      pragma Inline (Set);
      --  Set the self id for the current task

      function Self return Task_Id;
      pragma Inline (Self);
      --  Return a pointer to the Ada Task Control Block of the calling task

   end Specific;

   package body Specific is separate;
   --  The body of this package is target specific

   ----------------
   -- Init_Mutex --
   ----------------

   function Init_Mutex (L : RTS_Lock_Ptr; Prio : Any_Priority) return int
   is
      Attributes : aliased pthread_mutexattr_t;
      Result     : int;
      Result_2   : aliased int;

   begin
      Result := pthread_mutexattr_init (Attributes'Access);
      pragma Assert (Result = 0 or else Result = ENOMEM);

      if Result = ENOMEM then
         return Result;
      end if;

      --  Locking policy is always Ceiling
      Result := pthread_mutexattr_setprotocol
        (Attributes'Access, PTHREAD_PRIO_PROTECT);
      pragma Assert (Result = 0);

      Result := pthread_mutexattr_getprotocol
        (Attributes'Access, Result_2'Access);
      if Result_2 /= PTHREAD_PRIO_PROTECT then
         raise Program_Error with "setprotocol failed";
      end if;

      Result := pthread_mutexattr_setprioceiling
         (Attributes'Access, To_Target_Priority (Prio));
      pragma Assert (Result = 0);

      Result := pthread_mutex_init (L, Attributes'Access);
      pragma Assert (Result = 0 or else Result = ENOMEM);

      Result_2 := pthread_mutexattr_destroy (Attributes'Access);
      pragma Assert (Result_2 = 0);

      return Result;
   end Init_Mutex;

   ----------------
   -- Initialize --
   ----------------

   procedure Initialize (Environment_Task : ST.Task_Id)
   is
      Result : Interfaces.C.int;
   begin
      Result := pthread_sigmask
         (SIG_SETMASK, null, Default_Signal_Mask'Access);
      Default_Signal_Mask_Initialized := Result = 0;

      Specific.Initialize;
      Operations.Environment_Task := Environment_Task;
      Environment_Task.Common.LL.Thread := pthread_self;
      Enter_Task (Environment_Task);
   end Initialize;

   ----------
   -- Self --
   ----------

   function Self return ST.Task_Id renames Specific.Self;

   ---------------------
   -- Monotonic_Clock --
   ---------------------

   function Monotonic_Clock return Time is
      TS     : aliased timespec;
      Result : Interfaces.C.int;
   begin
      Result := clock_gettime
        (clock_id => OS_Constants.CLOCK_RT_Ada, tp => TS'Unchecked_Access);
      pragma Assert (Result = 0);

      return To_Duration (TS);
   end Monotonic_Clock;

   -------------------
   -- RT_Resolution --
   -------------------

   function RT_Resolution return Time
   is
      TS     : aliased timespec;
      Result : Interfaces.C.int;
   begin
      Result := clock_getres (OS_Constants.CLOCK_RT_Ada, TS'Access);
      pragma Assert (Result = 0);
      return To_Duration (TS);
   end RT_Resolution;

   -----------
   -- Sleep --
   -----------

   procedure Sleep
     (Self_ID : ST.Task_Id;
      Reason  : System.Tasking.Task_States)
   is
      pragma Unreferenced (Reason);

      Result : Interfaces.C.int;

   begin
      Result :=
        pthread_mutex_lock (mutex => Self_ID.Common.LL.L'Access);
      pragma Assert (Result = 0);

      --  If Wakeup was already called before Self_ID.Common.LL.L was locked,
      --  we simply keep running (don't call pthread_cond_wait)

      if not Self_ID.Common.Wakeup_Signaled then
         Result :=
           pthread_cond_wait
             (cond  => Self_ID.Common.LL.CV'Access,
              mutex => (Self_ID.Common.LL.L'Access));

         --  EINTR is not considered a failure

         pragma Assert (Result = 0 or else Result = EINTR);
      end if;

      Self_ID.Common.Wakeup_Signaled := False;

      Result :=
        pthread_mutex_unlock (mutex => Self_ID.Common.LL.L'Access);
      pragma Assert (Result = 0);
   end Sleep;

   -----------------
   -- Delay_Until --
   -----------------

   procedure Delay_Until (Abs_Time : Time)
   is
      Result : int;

   begin
      --  FIFO_Within_Priorities dispatching policy. If delay is not in the
      --  future the task must simply yield the CPU (RM D.2.3(7/2)).

      if Monotonic_Clock >= Abs_Time then
         Result := sched_yield;
         pragma Assert (Result = 0);

      --  Delay the task
      else
         declare
            Self_ID : constant Task_Id := Specific.Self;
            Request : aliased timespec := To_Timespec (Abs_Time);

         begin
            Result :=
              pthread_mutex_lock (mutex => Self_ID.Common.LL.L'Access);

            if Result /= 0 then
               raise Tasking_Error with
                    "pthread_mutex_lock returned unexpected value: "
                    & Result'Image;
            end if;

            loop
               Result :=
                 pthread_cond_timedwait
                   (cond    => Self_ID.Common.LL.CV'Access,
                    mutex   => Self_ID.Common.LL.L'Access,
                    abstime => Request'Access);

               if Result = 0 then
                  --  Spurious wakeup due to interrupt. Go around the loop and
                  --  wait again. The delay amount is absolute, so we don't
                  --  need to read the clock or do any time calculations. Note
                  --  that the mutex has already been reacquired in this case.

                  null;

               elsif Result = ETIMEDOUT then

                  --  pthread_cond_timedwait timed out, which is what we want

                  exit;

               else
                  raise Tasking_Error with
                    "pthread_cond_timedwait returned unexpected value: "
                    & Result'Image;
               end if;
            end loop;

            pragma Assert (Monotonic_Clock >= Abs_Time);

            Result :=
              pthread_mutex_unlock (mutex => Self_ID.Common.LL.L'Access);
            pragma Assert (Result = 0);
         end;
      end if;
   end Delay_Until;

   -----------------
   -- Wakeup --
   -----------------

   procedure Wakeup (T : ST.Task_Id; Reason : System.Tasking.Task_States) is
      pragma Unreferenced (Reason);
      Result : Interfaces.C.int;
   begin
      Result := pthread_mutex_lock (mutex => T.Common.LL.L'Access);
      pragma Assert (Result = 0);

      --  Wakeup_Signaled avoids a potential race condition, in case this is
      --  called just before T calls Sleep.

      pragma Assert (not T.Common.Wakeup_Signaled);
      T.Common.Wakeup_Signaled := True;

      Result := pthread_cond_signal (T.Common.LL.CV'Access);
      pragma Assert (Result = 0);

      Result := pthread_mutex_unlock (mutex => T.Common.LL.L'Access);
      pragma Assert (Result = 0);
   end Wakeup;

   ---------------------
   -- Is_Task_Context --
   ---------------------

   function Is_Task_Context return Boolean
   is
   begin
      return True;
   end Is_Task_Context;

   ------------------
   -- Set_Priority --
   ------------------

   procedure Set_Priority
     (T                   : ST.Task_Id;
      Prio                : System.Any_Priority)
   is
      Result : Interfaces.C.int;
      Old    : constant System.Any_Priority := Get_Priority (T);

   begin
      Result := pthread_setschedprio
        (T.Common.LL.Thread, To_Target_Priority (Prio));
      pragma Assert (Result = 0);

      if T.Common.LL.Thread = pthread_self
        and then Old > Prio
      then
         --  When lowering the priority via a pthread_setschedprio, QNX ensures
         --  that the running thread remains in the head of the FIFO for tne
         --  new priority. Annex D expects the thread to be requeued so let's
         --  yield to the other threads of the same priority.
         Result := sched_yield;
         pragma Assert (Result = 0);
      end if;
   end Set_Priority;

   ------------------
   -- Get_Priority --
   ------------------

   function Get_Priority (T : ST.Task_Id) return System.Any_Priority is
      Sched_Param : aliased struct_sched_param;
      Result : Interfaces.C.int;
   begin
      Result := pthread_getschedparam
         (T.Common.LL.Thread, null, Sched_Param'Access);
      pragma Assert (Result = 0);
      return To_System_Priority (Sched_Param.sched_priority);
   end Get_Priority;

   ----------------
   -- Enter_Task --
   ----------------

   procedure Enter_Task (Self_ID : ST.Task_Id) is
      use Multiprocessors;

      function Thread_Ctl
        (Command : Interfaces.C.unsigned;
         Runmask : Interfaces.C.size_t) return Interfaces.C.int
      with
        Import, Convention => C, External_Name => "ThreadCtl";
      --  Thread_Ctl is a generic thread control function in QNX.
      --  It is defined locally because in the C API its second
      --  argument is a void pointer that takes different actual
      --  pointer types or values depending on the command. This
      --  particular instance of this function only accepts the
      --  NTO_TCTL_RUNMASK command. The void * pointer in the C
      --  interface is interpreted as bitmask for this command.
      --  In the binding size_t is used as an integer type that
      --  always has the same size as a pointer.

      NTO_TCTL_RUNMASK : constant := 4;
      --  Command for Thread_Ctl. Using this command in Thread_Ctl
      --  allows the caller to pass a bitmask that describes on
      --  which CPU the current thread is allowed to run on.

      Result  : Interfaces.C.int;
      Runmask : Interfaces.C.size_t;
   begin
      Enable_Signals;

      Self_ID.Common.LL.LWP := lwp_self;

      Specific.Set (Self_ID);

      if Self_ID.Common.Base_CPU /= Not_A_Specific_CPU then
         Runmask := Interfaces.C.size_t
                      (2 ** Natural (Self_ID.Common.Base_CPU - CPU'First));
         Result := Thread_Ctl (NTO_TCTL_RUNMASK, Runmask);
         pragma Assert (Result = 0);
      end if;
      System.Tasking.Debug.Add_Task_Id (Self_ID);
   end Enter_Task;

   --------------------
   -- Initialize_TCB --
   --------------------

   procedure Initialize_TCB (Self_ID : ST.Task_Id; Succeeded : out Boolean) is
      Result     : Interfaces.C.int;
      Cond_Attr  : aliased pthread_condattr_t;

   begin
      --  Give the task a unique serial number

      Result := Init_Mutex (Self_ID.Common.LL.L'Access, Any_Priority'Last);
      pragma Assert (Result = 0);

      if Result /= 0 then
         Succeeded := False;
         return;
      end if;

      Result := pthread_condattr_init (Cond_Attr'Access);
      pragma Assert (Result = 0 or else Result = ENOMEM);

      if Result = 0 then
         Result := pthread_condattr_setclock
            (Cond_Attr'Access, OS_Constants.CLOCK_RT_Ada);
         pragma Assert (Result = 0);

         Result :=
           pthread_cond_init
             (Self_ID.Common.LL.CV'Access, Cond_Attr'Access);
         pragma Assert (Result = 0 or else Result = ENOMEM);
      end if;

      if Result = 0 then
         Succeeded := True;
      else
         Result := pthread_mutex_destroy
            (Self_ID.Common.LL.L'Access);
         pragma Assert (Result = 0);

         Succeeded := False;
      end if;

      Result := pthread_condattr_destroy (Cond_Attr'Access);
      pragma Assert (Result = 0);
   end Initialize_TCB;

   -----------------
   -- Create_Task --
   -----------------

   procedure Create_Task
     (T          : ST.Task_Id;
      Wrapper    : System.Address;
      Stack_Size : System.Parameters.Size_Type;
      Priority   : System.Any_Priority;
      Base_CPU   : System.Multiprocessors.CPU_Range;
      Succeeded  : out Boolean)
   is
      pragma Unreferenced (Base_CPU);
      use type Interfaces.C.size_t;
      use type Parameters.Size_Type;
      Attributes               : aliased pthread_attr_t;
      Adjusted_Stack_Size      : Interfaces.C.size_t;
      Page_Size                : constant Interfaces.C.size_t :=
                                   Interfaces.C.size_t (Get_Page_Size);
      Sched_Param              : aliased struct_sched_param;
      Result                   : Interfaces.C.int;

      function Thread_Body_Access is new
        Ada.Unchecked_Conversion (System.Address, Thread_Body);
   begin
      Adjusted_Stack_Size :=
         Interfaces.C.size_t (Stack_Size + Alternate_Stack_Size);

      if Stack_Base_Available then

         --  If Stack Checking is supported then allocate 2 additional pages:

         --  In the worst case, stack is allocated at something like
         --  N * Get_Page_Size - epsilon, we need to add the size for 2 pages
         --  to be sure the effective stack size is greater than what
         --  has been asked.

         Adjusted_Stack_Size := Adjusted_Stack_Size + 2 * Page_Size;
      end if;

      --  Round stack size as this is required by some OSes (Darwin)

      Adjusted_Stack_Size := Adjusted_Stack_Size + Page_Size - 1;
      Adjusted_Stack_Size :=
        Adjusted_Stack_Size - Adjusted_Stack_Size mod Page_Size;

      Result := pthread_attr_init (Attributes'Access);
      pragma Assert (Result = 0 or else Result = ENOMEM);

      if Result /= 0 then
         Succeeded := False;
         return;
      end if;

      Result :=
        pthread_attr_setdetachstate
          (Attributes'Access, PTHREAD_CREATE_DETACHED);
      pragma Assert (Result = 0);

      Result :=
        pthread_attr_setstacksize
          (Attributes'Access, Adjusted_Stack_Size);
      pragma Assert (Result = 0);

      --  Set thread priority
      Sched_Param.sched_priority := To_Target_Priority (Priority);

      Result := pthread_attr_setinheritsched
        (Attributes'Access, PTHREAD_EXPLICIT_SCHED);
      pragma Assert (Result = 0);

      Result := pthread_attr_setschedparam
        (Attributes'Access, Sched_Param'Access);
      pragma Assert (Result = 0);

      Result := pthread_attr_setschedpolicy
        (Attributes'Access, SCHED_FIFO);

      pragma Assert (Result = 0);

      --  The QNX Certified Products Defect Notification from February 2025
      --  (QMS3263) lists PR 2894086. This defect causes a memory leak when
      --  pthread_create is interrupted by a signal and later resumed. To avoid
      --  avoid such a leak the document suggests to disable signals while
      --  calling pthread_create. The signal mask of the calling thread is
      --  restored after the call to pthread_create.

      --  The write to T.Common.LL.Thread is not racy with regard to the
      --  created thread because the created thread will not access it until
      --  we release the RTS lock (or the current task's lock when
      --  Restricted.Stages is used). One can verify that by inspecting the
      --  Task_Wrapper procedures.

      Disable_Signals;
      Result := pthread_create
        (T.Common.LL.Thread'Access,
         Attributes'Access,
         Thread_Body_Access (Wrapper),
         To_Address (T));
      pragma Assert (Result = 0 or else Result = EAGAIN);
      Enable_Signals;
      Succeeded := Result = 0;

      Result := pthread_attr_destroy (Attributes'Access);
      pragma Assert (Result = 0);
   end Create_Task;

   ---------------------
   -- Disable_Signals --
   ---------------------

   procedure Disable_Signals
   is
      Set    : aliased sigset_t;
      Result : Interfaces.C.int;
   begin
      --  If the default signal mask is not initialized there is no point in
      --  disabling signals since we can't enable them again. Not enabling them
      --  might impact the runtimes functionality so we rather accept the
      --  possible memory leak.
      if not Default_Signal_Mask_Initialized then
         return;
      end if;

      --  If any of the operations of setting up the signal mask fails we abort
      --  disabling the signals. The function to enable the signals doesn't
      --  need to care about this. It will simply restore the default signal
      --  mask if it was successfully initialized. If the signals are not
      --  disabled this is a no-op.
      Result := sigemptyset (Set'Access);
      if Result /= 0 then
         return;
      end if;
      for S in SIGHUP .. SIGXFSZ loop
         Result := sigaddset (Set'Access, Signal (S));
         if Result /= 0 then
            return;
         end if;
      end loop;
      Result := pthread_sigmask (SIG_BLOCK, Set'Access, null);
      pragma Assert (Result = 0);
   end Disable_Signals;

   --------------------
   -- Enable_Signals --
   --------------------

   procedure Enable_Signals
   is
      Result : Interfaces.C.int;
   begin
      if not Default_Signal_Mask_Initialized then
         return;
      end if;
      Result := pthread_sigmask
         (SIG_SETMASK, Default_Signal_Mask'Access, null);
      pragma Assert (Result = 0);
   end Enable_Signals;

end System.Task_Primitives.Operations;
