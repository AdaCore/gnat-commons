------------------------------------------------------------------------------
--                                                                          --
--                         GNAT RUN-TIME COMPONENTS                         --
--                                                                          --
--                          A D A . T E X T _ I O                           --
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

--  Simplified C-based version for embedded targets not requiring file I/O.

with Interfaces.C;
with System.Text_IO;

package body Ada.Text_IO with
  SPARK_Mode => Off,
  Refined_State => (File_System => null)
is

   Stdin : constant System.Text_IO.File_Type with
      Import,
      Convention    => C,
      External_Name => "stdin";

   Stdout : constant System.Text_IO.File_Type with
      Import,
      Convention    => C,
      External_Name => "stdout";

   ---------
   -- Get --
   ---------

   procedure Get (C : out Character)
   is
   begin
      System.Text_IO.Get (C, Stdin);
   end Get;

   ---------
   -- Put --
   ---------

   procedure Put (Item : Character)
   is
   begin
      System.Text_IO.Put (Item, Stdout);
   end Put;

   ---------
   -- Put --
   ---------

   procedure Put (Item : String)
   is
   begin
      System.Text_IO.Put (Item, Stdout);
   end Put;

   --------------
   -- Put_Line --
   --------------

   procedure Put_Line (Item : String)
   is
   begin
      System.Text_IO.Put (Item, Stdout);
      New_Line;
   end Put_Line;

   --------------
   -- New_Line --
   --------------

   procedure New_Line
   is
      use type Interfaces.C.int;
      function Fflush (Fp : System.Text_IO.File_Type) return Interfaces.C.int
         with Import, Convention => C, External_Name => "fflush";
      Result : Interfaces.C.int;
   begin
      System.Text_IO.Put (ASCII.LF, Stdout);

      --  QNX stdout isn't line-buffered, hence force a flush to get a similar
      --  behavior across targets.
      Result := Fflush (Stdout);
      pragma Assert (Result = 0);
   end New_Line;

end Ada.Text_IO;
