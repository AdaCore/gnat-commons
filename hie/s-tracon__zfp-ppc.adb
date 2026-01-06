------------------------------------------------------------------------------
--                                                                          --
--                         GNAT COMPILER COMPONENTS                         --
--                                                                          --
--             S Y S T E M . T R A C E B A C K _ C O N T R O L              --
--                                                                          --
--                                 B o d y                                  --
--                                                                          --
--                                                                          --
--             Copyright (C) 2012-2026, Free Software Foundation, Inc.      --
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

--  This is the System.Traceback_Control implementation for PPC.

package body System.Traceback_Control is

   --------------------
   --  Forced_Callee --
   --------------------

   --  The PPC ABIs have an unusual characteristic: the return address saved
   --  by a subprogram is located in its caller's frame, and the save
   --  operation only occurs if the function performs a call.

   --  To make Call_Chain able to consistently retrieve its own return
   --  address, we define Forced_Callee and call it.  This routine should
   --  never be inlined.

   procedure Forced_Callee is
      Dummy : aliased Integer := 0;
      pragma Volatile (Dummy);
      pragma Warnings (Off, Dummy);
      --  Force allocation of a frame. Dummy must be both volatile and
      --  referenced (achieved by declaring it aliased). Suppress warning
      --  that it could be declared a constant, and that pragma Volatile
      --  has no effect (it forces creation of the frame).
   begin
      null;
   end Forced_Callee;

   ------------------------
   --  Frame_Link_Offset --
   ------------------------

   function Frame_Link_Offset return SE.Storage_Offset is
      Link_Offset : constant := 0;
   begin
      return Link_Offset;
   end Frame_Link_Offset;

   ---------------------------
   --  Is_Topframe_Retaddr  --
   ---------------------------

   function Is_Topframe_Retaddr (Retaddr : System.Address) return Boolean is
   begin
      --  Call-chain entry points are marked with a null return address:

      return Retaddr = System.Null_Address;
   end Is_Topframe_Retaddr;

   -----------------------------
   --  Retaddr_To_Call_Offset --
   -----------------------------

   function Retaddr_To_Call_Offset (Retaddr : System.Address)
      return SE.Storage_Offset
   is
      pragma Unreferenced (Retaddr);
      PC_Adjust : constant := 4;
   begin
      return PC_Adjust;
   end Retaddr_To_Call_Offset;

   -----------------------------
   --  Return_Address_Offset  --
   -----------------------------

   function Return_Address_Offset return SE.Storage_Offset is

      --  The return address slot is located right past the 4bytes back-chain
      --  link in a frame:
      Return_Address_Slot_Offset : constant := 4;
   begin
      return Return_Address_Slot_Offset;
   end Return_Address_Offset;

end System.Traceback_Control;
