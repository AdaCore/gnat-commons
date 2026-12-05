------------------------------------------------------------------------------
--                                                                          --
--                         GNAT COMPILER COMPONENTS                         --
--                                                                          --
--                     S Y S T E M . T R A C E B A C K                      --
--                                                                          --
--                                 B o d y                                  --
--                                                                          --
--         Copyright (C) 1999-2026, Free Software Foundation, Inc.          --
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
-- It is now maintained by Ada Core Technologies Inc (http://www.gnat.com). --
--                                                                          --
------------------------------------------------------------------------------

with System.Address_To_Access_Conversions;
with System.Unsigned_Types;

--  The unit is an implementation of Traceback for bareboard targets with
--  certification needs, providing an all Ada implementation with a very
--  simple parameterization scheme (see System.Traceback_Control below).

--  The general principle of operation is similar: assuming a simple memory
--  organization of the call stack frames with both a return address and a
--  back-link expected to be stored at a fixed offset from a given frame
--  pointer. For "main" calling "A" calling "B", something like:
--
--  SP        <------ stack memory, frames push this way                 TOP
--  |         <------ (decreasing addresses) on calls                      |
--  v                                                                      v
--  |<----- frame for B ----->|<----- frame for A ----->|< frame for main >|
--  .                         .                         .                  .
--  .    ------------------------  ------------------------                .
--  .    |                    . v  |                    . v                .
--  #====|====================#====|====================#==================#
--  # link | ... | ret@ | ... # link | ... | ret@ | ... # link ...         #
--  #===============|=========#===============|=========#==================#
--  .               v         .               v         .                  .
--  .      1 or more insn past    .    1 or more insn past      .          .
--  .      the call to B in A     .    the call to A in main    .          .
--  .      For ARM ret@ and link are swapped                               .

--  Computing a backtrace consists in walking up the link chains starting from
--  the current frame, latching the address of calls at each step and stopping
--  when the top frame is reached.

--  This is pretty much generic except for two ABI details that vary across
--  OS implementations: the frame pointer to return address offset, and
--  the characterization of the top-of-stack frame. We rely on a separate
--  Traceback_Control package to expose a consistent abstraction of those
--  differences.

with System.Traceback_Control; use System.Traceback_Control;

--  We expect Traceback_Control to expose:
--
--     function Return_Address_Offset return System.Address;
--     --  Relative to a given frame pointer, the constant offset at which the
--     --  return address for this frame is stored.
--
--     FP  RA_Offset
--      |----------->|
--      v            v
--     #=====================...
--     # link | ... | ret@ | ...
--     #=====================...
--
--     Note: On ARM ret@ and link are swapped.
--
--  Then:
--
--     function Is_Topframe_Retaddr (Retaddr : System.Address) return boolean;
--     --  Whether the provided Retaddr signals a top-of-stack frame.

with System.Storage_Elements; use System.Storage_Elements;
package body System.Traceback is

   package Addr is new System.Address_To_Access_Conversions (System.Address);

   package CTL renames System.Traceback_Control;

   -----------------
   -- Frame links --
   -----------------

   function Link_From (Frame : System.Address) return System.Address;
   --  For a given subprogram frame, return the address of the next
   --  frame in the call chain.

   pragma Inline (Link_From);

   function Link_From (Frame : System.Address) return System.Address is
   begin
      return Addr.To_Pointer (Frame - CTL.Frame_Link_Offset).all;
   end Link_From;

   ---------------
   -- Frame PCs --
   ---------------

   function Retaddr_From (Frame : System.Address) return System.Address;
   --  Return the return address for a given frame

   pragma Inline (Retaddr_From);

   function Retaddr_From (Frame : System.Address) return System.Address is
   begin
      --  Here, the offset at which we expect to find the return address
      --  in the frame is part of control parameters.

      return Addr.To_Pointer (Frame + CTL.Return_Address_Offset).all;
   end Retaddr_From;

   ----------------------------------
   -- Identifying the Top of stack --
   ----------------------------------

   function Top_Of_Stack_At (Frame : System.Address) return Boolean;
   --  Whether the provided Frame pointer designates a call chain entry point.

   pragma Inline (Top_Of_Stack_At);

   function Top_Of_Stack_At (Frame : System.Address) return Boolean is
   begin
      --  Two indicators we expect are a null frame pointer (back-link from
      --  the previous frame) or a particular return address with variations
      --  across target ABIs. We add an extra alignment check only to prevent
      --  erroneous memory accesses in case something unexpected happens.

      return Frame = System.Null_Address
        or else
          System.Storage_Elements."mod" (Frame, System.Address'Alignment) /= 0
        or else CTL.Is_Topframe_Retaddr (Retaddr_From (Frame));
   end Top_Of_Stack_At;

   ------------------
   --  Call_Chain  --
   ------------------

   procedure Call_Chain
     (Traceback   : in out System.Traceback_Entries.Tracebacks_Array;
      Max_Len     : Natural;
      Len         : out Natural;
      Exclude_Min : System.Address := System.Null_Address;
      Exclude_Max : System.Address := System.Null_Address;
      Skip_Frames : Natural := 1) is

      pragma Assert (Return_Address_Offset mod System.Address'Alignment = 0);

      --  Size of call instruction to subtract from return address to get the
      --  PC of the corresponding call instruction.

      Frame : System.Address;
      --  Frame being processed

      Last : Integer := Traceback'First - 1;
      --  Index of last traceback written to the buffer

      function Builtin_Frame_Address
        (Level : System.Unsigned_Types.Unsigned) return System.Address;
      pragma Import
        (Intrinsic, Builtin_Frame_Address, "__builtin_frame_address");

      --  Provide means to sanity check the validity of a PC, as some CTL
      --  functions might try to read the code at the return addresses we
      --  find and we might get arbitrary return addresses when reaching
      --  the top of a call chain.

      function Likely_Invalid (Pc : System.Address) return Boolean;

      --  A typical manifestation of a bogus return address is when it appears
      --  "negative" in environments where code addresses are typically
      --  positive if we intepret a system.address as a signed integer. Or
      --  vice-versa. The check we do then simply consists in verifying that
      --  the most significant bit of an address we find is the same as that
      --  of our own code address, the latter assumed valid.

      function Shift_Right
        (Addr : Integer_Address; N : Natural) return Integer_Address;
      pragma Import (Intrinsic, Shift_Right);

      function MSB (Pc : System.Address) return Boolean;

      function MSB (Pc : System.Address) return Boolean is
      begin
         return Shift_Right (To_Integer (Pc), System.Word_Size - 1) /= 0;
      end MSB;

      This_MSB : constant Boolean := MSB (Call_Chain'Code_Address);

      function Likely_Invalid (Pc : System.Address) return Boolean is
      begin
         return MSB (Pc) /= This_MSB;
      end Likely_Invalid;

   --  Start of processing for Call_Chain

   begin
      CTL.Forced_Callee;
      --  See Traceback_Control

      Len := 0;

      --  Start with the frame pointer for the current frame.

      Frame := Builtin_Frame_Address (0);

      --  Skip the first Skip_Frames frames, as required by our spec. If we
      --  happen to hit the top of stack while doing so, just yield an empty
      --  trace. We expect this never to happen in regular circumstances of
      --  calls issued by the other parts of the runtime library.

      for J in 1 .. Skip_Frames loop
         if Top_Of_Stack_At (Frame) then
            pragma Annotate (Gnatcheck, Exempt_On, "Improper_Returns",
                             "improper stack frame");
            return;
            pragma Annotate (Gnatcheck, Exempt_Off, "Improper_Returns");
         end if;

         Frame := Link_From (Frame);
      end loop;

      pragma Assert (Frame /= System.Null_Address);

      --  Now walk up recording call addresses as we go. Stop when the top
      --  of stack is reached or when the provided trace buffer is full.
      --  Don't record addresses in the provided exclusion range, typically
      --  used to leave aside frames from our exception propagation internals.

      while not Top_Of_Stack_At (Frame)
        and then Last < Traceback'Last
        and then Len < Max_Len
      loop

         declare
            Ret_Addr : constant System.Address := Retaddr_From (Frame);
            Call_Addr : System.Address;
         begin

            --  An invalid return address is a typical indication of this
            --  loop having reached the top of the call stack or of something
            --  unexpected during our walk. Better stop there either way.

            if Likely_Invalid (Ret_Addr) then
               return;
            end if;

            Call_Addr := Ret_Addr - CTL.Retaddr_To_Call_Offset (Ret_Addr);

            if To_Integer (Call_Addr) not in
                 To_Integer (Exclude_Min) .. To_Integer (Exclude_Max)
            then
               Last := Last + 1;
               Len := Len + 1;
               Traceback (Last) := Call_Addr;
            end if;

            Frame := Link_From (Frame);
         end;

         pragma Assert (Frame /= System.Null_Address);
      end loop;
   end Call_Chain;

end System.Traceback;
