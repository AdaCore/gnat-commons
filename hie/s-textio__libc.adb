------------------------------------------------------------------------------
--                                                                          --
--                         GNAT RUN-TIME COMPONENTS                         --
--                                                                          --
--                       S Y S T E M . T E X T _ I O                        --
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
package body System.Text_IO
is

   ---------
   -- Get --
   ---------

   procedure Get (C    : out Character;
                  File :     File_Type)
   is
      function Fgetc (Fp : File_Type) return Interfaces.C.int with
         Import,
         Convention    => C,
         External_Name => "fgetc";
      Result : constant Interfaces.C.int := Fgetc (File);
   begin
      pragma Assert (Result in Character'Pos (Character'First)
                               .. Character'Pos (Character'Last));
      C := Character'Val (Result);
   end Get;

   ---------
   -- Put --
   ---------

   procedure Put (Item : Character;
                  File : File_Type)
   is
      use type Interfaces.C.int;
      function Fputc (C  : Interfaces.C.int;
                      Fp : File_Type) return Interfaces.C.int with
         Import,
         Convention    => C,
         External_Name => "fputc";
      Result : constant Interfaces.C.int :=
         Fputc (Character'Pos (Item), File);
   begin
      pragma Assert (Character'Pos (Item) = Result);
   end Put;

   ---------
   -- Put --
   ---------

   procedure Put (Item : String;
                  File : File_Type)
   is
      use type Interfaces.C.size_t;
      function Fwrite (Buf     : String;
                       Size    : Interfaces.C.size_t;
                       N_Items : Interfaces.C.size_t;
                       Fp      : File_Type) return Interfaces.C.size_t with
         Import,
         Convention    => C,
         External_Name => "fwrite";
      Result : constant Interfaces.C.size_t :=
        Fwrite (Item, Interfaces.C.size_t (Item'Length), 1, File);
   begin
      --  On success fwrite returns the number of items written. Since we
      --  always write one item, it should always return 1. The only exception
      --  are items with a length of 0. In this case it will return 0.
      pragma Assert (Result = 1 or else (Result = 0 and Item'Length = 0));
   end Put;

end System.Text_IO;
