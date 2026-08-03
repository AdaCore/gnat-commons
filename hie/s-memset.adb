------------------------------------------------------------------------------
--                                                                          --
--                         GNAT RUN-TIME COMPONENTS                         --
--                                                                          --
--                     S Y S T E M .  M E M O R Y _ S E T                   --
--                                                                          --
--                                 B o d y                                  --
--                                                                          --
--            Copyright (C) 2006-2026, Free Software Foundation, Inc.       --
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

with System.Memory_Types; use System.Memory_Types;
with System.Storage_Elements; use System.Storage_Elements;

package body System.Memory_Set is

   ------------
   -- memset --
   ------------

   function memset (M : Address; C : Integer; Size : size_t) return Address is
      One_Per_Byte : constant Word := Word'Last / Word (Byte'Last);
      --  A word holding 16#01# in each of its bytes: 16#01_01_..._01#
      --
      --  Read in base 256, Word'Last has 16#FF# in every digit and Byte'Last
      --  is that same largest digit, so the quotient has 16#01# in every
      --  digit, just as 99999999 / 9 = 11111111 in base 10. The expression
      --  is static, so no division is performed at run time.

      B  : constant Byte := Byte (C mod 256);
      D  : Address := M;
      N  : size_t := Size;
      CW : Word;

   begin
      --  Try to set per word, if alignment constraints are respected

      if (To_Integer (D) and (Word'Alignment - 1)) = 0 then

         --  Replicate the byte to be written in every byte of a word. The
         --  multiplication shifts a copy of B into each byte lane, with no
         --  carry between lanes because B fits in a byte, so this needs no
         --  special casing on the word size.

         CW := Word (B) * One_Per_Byte;

         while N >= Word_Unit loop
            declare
               DW : Word with Import, Address => D;
            begin
               DW := CW;
            end;
            N := N - Word_Unit;
            D := D + Storage_Count (Word_Unit);
         end loop;
      end if;

      --  Set the remaining byte per byte

      while N > 0 loop
         declare
            DB : Byte with Import, Address => D;
         begin
            DB := B;
         end;
         N := N - Byte_Unit;
         D := D + Storage_Count (Byte_Unit);
      end loop;

      return M;
   end memset;

end System.Memory_Set;
