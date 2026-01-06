------------------------------------------------------------------------------
--                                                                          --
--                         GNAT RUN-TIME COMPONENTS                         --
--                                                                          --
--                        S Y S T E M . T E X T _ I O                       --
--                                                                          --
--                                 B o d y                                  --
--                                                                          --
--                     Copyright (C) 1995-2026, AdaCore                     --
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

with Interfaces.C;

package body System.Text_IO
is

   procedure Get (C : out Character)
   is
      function Getchar return Interfaces.C.int with
         Import,
         Convention    => C,
         External_Name => "getchar";
      Result : constant Interfaces.C.int := Getchar;
   begin
      pragma Assert (Result in Character'Pos (Character'First)
                               .. Character'Pos (Character'Last));
      C := Character'Val (Result);
   end Get;

   procedure Put (Item : Character)
   is
      use type Interfaces.C.int;
      function Putchar (Item : Interfaces.C.int) return Interfaces.C.int with
         Import,
         Convention    => C,
         External_Name => "putchar";
      Int_Char : constant Interfaces.C.int :=
         Interfaces.C.int (Character'Pos (Item));
      Result : constant Interfaces.C.int := Putchar (Int_Char);
   begin
      pragma Assert (Int_Char = Result);
   end Put;

   procedure Put (Item : String)
   is
      use type Interfaces.C.int;
      function Puts (Item : String) return Interfaces.C.int with
         Import,
         Convention    => C,
         External_Name => "puts";
      Result : constant Interfaces.C.int :=
         Puts (Item & ASCII.NUL);
   begin
      pragma Assert (Result >= 0);
   end Put;

end System.Text_IO;
