------------------------------------------------------------------------------
--                                                                          --
--                         GNAT RUN-TIME COMPONENTS                         --
--                                                                          --
--          A D A . S T R I N G S . T E X T _ F O R M A T T E R S           --
--                                                                          --
--                                 S p e c                                  --
--                                                                          --
--            Copyright (C) 2026, Free Software Foundation, Inc.            --
--                                                                          --
-- GNAT is free software;  you can  redistribute it  and/or modify it under --
-- terms of the  GNU General Public License as published  by the Free Soft- --
-- ware  Foundation;  either version 3,  or (at your option) any later ver- --
-- sion.  GNAT is distributed in the hope that it will be useful, but WITH- --
-- OUT ANY WARRANTY;  without even the  implied warranty of MERCHANTABILITY --
-- or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU General Public License --
-- for  more details.  You should have  received  a copy of the GNU General --
-- Public License  distributed with GNAT; see file COPYING3.  If not, go to --
-- http://www.gnu.org/licenses for a complete copy of the license.          --
--                                                                          --
-- GNAT was originally developed  by the GNAT team at  New York University. --
-- Extensive contributions were provided by Ada Core Technologies Inc.      --
--                                                                          --
------------------------------------------------------------------------------

--  This package provides the formatter infrastructure used by the To_String
--  attribute. It is the Ada-compatible version; no Flare class types are used.
--  See the To_String RFC for the overall design.

with Ada.Strings.Text_Buffers;
with Ada.Strings.UTF_Encoding;
with Interfaces;
with System;
with System.Storage_Elements;
with System.Unsigned_Types;

package Ada.Strings.Text_Formatters with Preelaborate, Elaborate_Body is

   --  Root_Formatter_Parameters is reserved for future extensions that
   --  will allow per-call formatting hints (e.g., number of decimal places).
   --  Its full semantics are outside the scope of the current proposal.

   type Root_Formatter_Parameters is abstract tagged private;

   function Create
     (Self   : in out Root_Formatter_Parameters;
      Format : String) return Root_Formatter_Parameters is abstract;

   --  Root_Formatter_Type is the abstract base for all formatters. A
   --  formatter controls how To_String renders values into a Text_Buffers
   --  buffer.
   --
   --  Self is the sole controlling (specific-typed) parameter in every
   --  primitive. Buffer and Format are class-wide so that no primitive
   --  is simultaneously a primitive of more than one tagged type
   --  (which Ada prohibits).

   type Root_Formatter_Type is abstract tagged private;

   --  Elementary Types Support  --

   procedure Put_Address
     (Self      : in out Root_Formatter_Type;
      Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
      Type_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
      Item      : System.Address;
      Format    : Root_Formatter_Parameters'Class)
   is abstract;

   procedure Put_Access
     (Self      : in out Root_Formatter_Type;
      Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
      Type_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
      Item      : System.Storage_Elements.Storage_Array;
      Format    : Root_Formatter_Parameters'Class)
   is abstract;
   --  Ada access types may be a single address, or may contain more
   --  information depending on the implementation (e.g. bounds for arrays),
   --  so a byte array is passed as input.

   procedure Put_Null_Access
     (Self      : in out Root_Formatter_Type;
      Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
      Type_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
      Format    : Root_Formatter_Parameters'Class)
   is abstract;
   --  For a null access value, in place of Put_Access or Put_Address:
   --  there is no representation to pass, but Type_Name still
   --  identifies which access type the null value belongs to.

   procedure Put_Enumeration
     (Self       : in out Root_Formatter_Type;
      Buffer     : in out Text_Buffers.Root_Buffer_Type'Class;
      Type_Name  : Ada.Strings.UTF_Encoding.UTF_8_String;
      Value_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
      Value_Rep  : Long_Long_Long_Integer;
      Format     : Root_Formatter_Parameters'Class)
   is abstract;

   procedure Put_Boolean
     (Self   : in out Root_Formatter_Type;
      Buffer : in out Text_Buffers.Root_Buffer_Type'Class;
      Value  : Boolean;
      Format : Root_Formatter_Parameters'Class)
   is abstract;

   procedure Put_Integer_8
     (Self      : in out Root_Formatter_Type;
      Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
      Type_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
      Item      : Interfaces.Integer_8;
      Format    : Root_Formatter_Parameters'Class)
   is abstract;

   procedure Put_Integer_16
     (Self      : in out Root_Formatter_Type;
      Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
      Type_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
      Item      : Interfaces.Integer_16;
      Format    : Root_Formatter_Parameters'Class)
   is abstract;

   procedure Put_Integer_32
     (Self      : in out Root_Formatter_Type;
      Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
      Type_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
      Item      : Interfaces.Integer_32;
      Format    : Root_Formatter_Parameters'Class)
   is abstract;

   procedure Put_Integer_64
     (Self      : in out Root_Formatter_Type;
      Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
      Type_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
      Item      : Interfaces.Integer_64;
      Format    : Root_Formatter_Parameters'Class)
   is abstract;

   procedure Put_Integer_128
     (Self      : in out Root_Formatter_Type;
      Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
      Type_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
      Item      : Long_Long_Long_Integer;
      Format    : Root_Formatter_Parameters'Class)
   is abstract;

   procedure Put_Unsigned_8
     (Self      : in out Root_Formatter_Type;
      Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
      Type_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
      Item      : Interfaces.Unsigned_8;
      Format    : Root_Formatter_Parameters'Class)
   is abstract;

   procedure Put_Unsigned_16
     (Self      : in out Root_Formatter_Type;
      Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
      Type_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
      Item      : Interfaces.Unsigned_16;
      Format    : Root_Formatter_Parameters'Class)
   is abstract;

   procedure Put_Unsigned_32
     (Self      : in out Root_Formatter_Type;
      Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
      Type_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
      Item      : Interfaces.Unsigned_32;
      Format    : Root_Formatter_Parameters'Class)
   is abstract;

   procedure Put_Unsigned_64
     (Self      : in out Root_Formatter_Type;
      Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
      Type_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
      Item      : Interfaces.Unsigned_64;
      Format    : Root_Formatter_Parameters'Class)
   is abstract;

   procedure Put_Unsigned_128
     (Self      : in out Root_Formatter_Type;
      Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
      Type_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
      Item      : System.Unsigned_Types.Long_Long_Long_Unsigned;
      Format    : Root_Formatter_Parameters'Class)
   is abstract;

   --  Put_Big_Integer is omitted: Ada.Numerics.Big_Numbers.Big_Integers uses
   --  finalization, which is incompatible with the No_Finalization restriction
   --  applied to the compiler's own run-time build. To be added in a
   --  subsequent patch once the restriction conflict is resolved.
   --
   --  procedure Put_Big_Integer
   --    (Self      : in out Root_Formatter_Type;
   --     Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
   --     Type_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
   --     Item      : Ada.Numerics.Big_Numbers.Big_Integers.Big_Integer;
   --     Format    : Root_Formatter_Parameters'Class)
   --  is abstract;

   procedure Put_Float_32
     (Self      : in out Root_Formatter_Type;
      Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
      Type_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
      Item      : Interfaces.IEEE_Float_32;
      Format    : Root_Formatter_Parameters'Class)
   is abstract;

   procedure Put_Float_64
     (Self      : in out Root_Formatter_Type;
      Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
      Type_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
      Item      : Interfaces.IEEE_Float_64;
      Format    : Root_Formatter_Parameters'Class)
   is abstract;

   --  Put_Big_Real is omitted for the same reason as Put_Big_Integer above
   --
   --  procedure Put_Big_Real
   --    (Self      : in out Root_Formatter_Type;
   --     Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
   --     Type_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
   --     Item      : Ada.Numerics.Big_Numbers.Big_Reals.Big_Real;
   --     Format    : Root_Formatter_Parameters'Class)
   --  is abstract;

   procedure Put_Fixed_Point_8
     (Self              : in out Root_Formatter_Type;
      Buffer            : in out Text_Buffers.Root_Buffer_Type'Class;
      Type_Name         : Ada.Strings.UTF_Encoding.UTF_8_String;
      Value             : Interfaces.Integer_8;
      Scale_Numerator   : Interfaces.Integer_32;
      Scale_Denominator : Interfaces.Integer_32;
      Aft               : Natural;
      Format            : Root_Formatter_Parameters'Class)
   is abstract;
   --  Scale_Numerator and Scale_Denominator are Integer_32, unlike Value:
   --  the type's Small is independent of its representation size, and a
   --  narrow (8-bit) fixed-point type can still have a Small with large
   --  components (e.g. delta 1.0 / 1000.0). Aft is the type's 'Aft value,
   --  the same one Value'Image uses, so the number of fractional digits
   --  printed here matches 'Image exactly.

   procedure Put_Fixed_Point_16
     (Self              : in out Root_Formatter_Type;
      Buffer            : in out Text_Buffers.Root_Buffer_Type'Class;
      Type_Name         : Ada.Strings.UTF_Encoding.UTF_8_String;
      Value             : Interfaces.Integer_16;
      Scale_Numerator   : Interfaces.Integer_32;
      Scale_Denominator : Interfaces.Integer_32;
      Aft               : Natural;
      Format            : Root_Formatter_Parameters'Class)
   is abstract;
   --  Scale_Numerator and Scale_Denominator are Integer_32; see
   --  Put_Fixed_Point_8. Aft: likewise.

   procedure Put_Fixed_Point_32
     (Self              : in out Root_Formatter_Type;
      Buffer            : in out Text_Buffers.Root_Buffer_Type'Class;
      Type_Name         : Ada.Strings.UTF_Encoding.UTF_8_String;
      Value             : Interfaces.Integer_32;
      Scale_Numerator   : Interfaces.Integer_32;
      Scale_Denominator : Interfaces.Integer_32;
      Aft               : Natural;
      Format            : Root_Formatter_Parameters'Class)
   is abstract;
   --  Aft is the type's 'Aft value; see Put_Fixed_Point_8.

   procedure Put_Fixed_Point_64
     (Self              : in out Root_Formatter_Type;
      Buffer            : in out Text_Buffers.Root_Buffer_Type'Class;
      Type_Name         : Ada.Strings.UTF_Encoding.UTF_8_String;
      Value             : Interfaces.Integer_64;
      Scale_Numerator   : Interfaces.Integer_64;
      Scale_Denominator : Interfaces.Integer_64;
      Aft               : Natural;
      Format            : Root_Formatter_Parameters'Class)
   is abstract;
   --  Aft is the type's 'Aft value; see Put_Fixed_Point_8.

   procedure Put_Fixed_Point_128
     (Self              : in out Root_Formatter_Type;
      Buffer            : in out Text_Buffers.Root_Buffer_Type'Class;
      Type_Name         : Ada.Strings.UTF_Encoding.UTF_8_String;
      Value             : Long_Long_Long_Integer;
      Scale_Numerator   : Long_Long_Long_Integer;
      Scale_Denominator : Long_Long_Long_Integer;
      Aft               : Natural;
      Format            : Root_Formatter_Parameters'Class)
   is abstract;
   --  Aft is the type's 'Aft value; see Put_Fixed_Point_8.

   --  Array Support  --

   procedure Open_Array
     (Self      : in out Root_Formatter_Type;
      Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
      Type_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
      Format    : Root_Formatter_Parameters'Class)
   is abstract;

   procedure List_First
     (Self      : in out Root_Formatter_Type;
      Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
      Dimension : Integer;
      Format    : Root_Formatter_Parameters'Class)
   is abstract;

   procedure List_Last
     (Self      : in out Root_Formatter_Type;
      Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
      Dimension : Integer;
      Named     : Boolean;
      Format    : Root_Formatter_Parameters'Class)
   is abstract;
   --  Named is True when this call follows the To_String of this
   --  dimension's index value (an enumeration-indexed dimension), in
   --  which case the formatter is expected to emit a key/value
   --  separator (e.g. " => ") before the element value that follows.
   --  It is False for a plain (non-indexed) dimension. Named reflects
   --  only the dimension identified by this call, independently of
   --  whether other dimensions of the same array are indexed.

   procedure List_Components
     (Self   : in out Root_Formatter_Type;
      Buffer : in out Text_Buffers.Root_Buffer_Type'Class;
      Format : Root_Formatter_Parameters'Class)
   is abstract;

   procedure List_Indexed_Components
     (Self   : in out Root_Formatter_Type;
      Buffer : in out Text_Buffers.Root_Buffer_Type'Class;
      Format : Root_Formatter_Parameters'Class)
   is abstract;
   --  Following this, the formatter expects to receive a sequence of
   --  {index(es), component value}.

   --  Record Support  --

   procedure Open_Record
     (Self      : in out Root_Formatter_Type;
      Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
      Type_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
      Format    : Root_Formatter_Parameters'Class)
   is abstract;

   procedure List_Discriminant
     (Self   : in out Root_Formatter_Type;
      Buffer : in out Text_Buffers.Root_Buffer_Type'Class;
      Name   : Ada.Strings.UTF_Encoding.UTF_8_String;
      Format : Root_Formatter_Parameters'Class)
   is abstract;

   procedure List_Component
     (Self   : in out Root_Formatter_Type;
      Buffer : in out Text_Buffers.Root_Buffer_Type'Class;
      Name   : Ada.Strings.UTF_Encoding.UTF_8_String;
      Format : Root_Formatter_Parameters'Class)
   is abstract;

   --  Protected Support  --

   procedure Open_Protected
     (Self      : in out Root_Formatter_Type;
      Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
      Type_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
      Format    : Root_Formatter_Parameters'Class)
   is abstract;
   --  Also calls List_Discriminant and List_Component

   --  Task Support  --

   procedure Open_Task
     (Self      : in out Root_Formatter_Type;
      Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
      Type_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
      Format    : Root_Formatter_Parameters'Class)
   is abstract;
   --  Also calls List_Discriminant

   --  String Printing Support  --

   procedure Put
     (Self   : in out Root_Formatter_Type;
      Buffer : in out Text_Buffers.Root_Buffer_Type'Class;
      Item   : String;
      Format : Root_Formatter_Parameters'Class)
   is abstract;

   procedure Wide_Put
     (Self   : in out Root_Formatter_Type;
      Buffer : in out Text_Buffers.Root_Buffer_Type'Class;
      Item   : Wide_String;
      Format : Root_Formatter_Parameters'Class)
   is abstract;

   procedure Wide_Wide_Put
     (Self   : in out Root_Formatter_Type;
      Buffer : in out Text_Buffers.Root_Buffer_Type'Class;
      Item   : Wide_Wide_String;
      Format : Root_Formatter_Parameters'Class)
   is abstract;

   procedure Put_UTF_8
     (Self   : in out Root_Formatter_Type;
      Buffer : in out Text_Buffers.Root_Buffer_Type'Class;
      Item   : Ada.Strings.UTF_Encoding.UTF_8_String;
      Format : Root_Formatter_Parameters'Class)
   is abstract;

   procedure Wide_Put_UTF_16
     (Self   : in out Root_Formatter_Type;
      Buffer : in out Text_Buffers.Root_Buffer_Type'Class;
      Item   : Ada.Strings.UTF_Encoding.UTF_16_Wide_String;
      Format : Root_Formatter_Parameters'Class)
   is abstract;

   procedure New_Line
     (Self   : in out Root_Formatter_Type;
      Buffer : in out Text_Buffers.Root_Buffer_Type'Class;
      Format : Root_Formatter_Parameters'Class)
   is abstract;

   --  Other Flow Indications  --

   procedure Open
     (Self   : in out Root_Formatter_Type;
      Buffer : in out Text_Buffers.Root_Buffer_Type'Class;
      Format : Root_Formatter_Parameters'Class)
   is abstract;

   procedure Close
     (Self   : in out Root_Formatter_Type;
      Buffer : in out Text_Buffers.Root_Buffer_Type'Class)
   is abstract;

   Default_Formatter  : constant Root_Formatter_Type'Class;
   Default_Parameters : constant Root_Formatter_Parameters'Class;

private

   --  Full type definitions completing the partial views above

   type Root_Formatter_Parameters is abstract tagged null record;
   type Root_Formatter_Type is abstract tagged null record;

   --  Package Default_Formatting defines the concrete formatter and
   --  parameter types and their primitive operations. The types are
   --  placed in a nested package so that they do not appear as homonyms
   --  of the abstract primitives declared above when the rtsfind
   --  machinery scans the entity chain of this package. The deferred
   --  constants Default_Formatter and Default_Parameters are completed
   --  below using these types.

   package Default_Formatting is

      Max_Array_Dim : constant := 8;
      --  Dimensions 1 .. Max_Array_Dim of an array with an
      --  enumeration-indexed dimension are tracked below with no
      --  allocation, covering every array dimensionality normally
      --  seen in practice. A dimension beyond Max_Array_Dim is
      --  tracked instead through the Overflow component below,
      --  allocated on demand, so that the rare case of an array with
      --  more dimensions than that, and an enumeration-indexed
      --  dimension deep enough to need it, costs no allocation for
      --  every ordinary array.

      type Dim_Flags is array (1 .. Max_Array_Dim) of Boolean;

      type Flex_Flags is array (Positive range <>) of Boolean;

      type Overflow_Dims (Extra_Count : Positive) is record
         Paren_Open  : Flex_Flags (1 .. Extra_Count) := (others => False);
         Saved_First : Flex_Flags (1 .. Extra_Count) := (others => True);
      end record;
      --  Paren_Open (K) and Saved_First (K) here correspond to
      --  absolute array dimension Max_Array_Dim + K; see Paren_Open
      --  and Saved_First below for dimensions 1 .. Max_Array_Dim.

      type Overflow_Access is access Overflow_Dims;

      Max_Inline_Depth : constant := 4;
      --  Up to this many array scopes (see Dim_Frame below) nest
      --  within one another, through any number of intervening
      --  record/task/protected scopes, with no allocation, covering
      --  every nesting normally seen in practice. A deeper array
      --  scope is tracked instead by a Dim_Frame allocated on demand.

      type Dim_Frame;
      type Frame_Access is access all Dim_Frame;

      type Dim_Frame is record
         Enclosing : Frame_Access;
         --  The next enclosing array scope's frame, if any (Cur_Dim,
         --  Pending_Named, Paren_Open, and Saved_First below are
         --  otherwise exactly as in Default_Formatter_Type's original,
         --  single-array design; scoping them per array scope, in a
         --  Dim_Frame of their own, is what keeps an inner array
         --  reached through a record or array component from
         --  disturbing an outer array's own still-open state).

         Pushed_At_Depth : Natural := 0;
         --  The formatter's Open_Depth (see Default_Formatter_Type)
         --  at the moment this frame's Open_Array call pushed it.
         --  Close consults this to tell whether it is closing the
         --  array that pushed the current frame (and so must pop it)
         --  or some other, non-array scope nested inside that array
         --  (which must leave the frame alone).

         Cur_Dim : Natural := 0;
         Pending_Named : Boolean := False;
         Paren_Open : Dim_Flags := (others => False);
         Saved_First : Dim_Flags := (others => True);

         Overflow : Overflow_Access := null;
         --  Cur_Dim, Pending_Named, Paren_Open, and Saved_First
         --  state for a dimension beyond Max_Array_Dim, grown on
         --  demand; see Ensure_Overflow in the package body.
      end record;

      type Frame_Array is
        array (1 .. Max_Inline_Depth) of aliased Dim_Frame;

      type Default_Formatter_Type is new Root_Formatter_Type with record
         First_Field : Boolean := True;
         --  Tracks whether the next List_Component, List_Discriminant, or
         --  List_First call is for the first field/element (so ", " is
         --  omitted before it). A single flag works correctly for nested
         --  records and for arrays with no enumeration-indexed dimension,
         --  since processing there is sequential and flat. It does not,
         --  by itself, work for a multidimensional array with an
         --  enumeration-indexed dimension that has further dimensions
         --  nested inside it: see Top below.

         Open_Depth : Natural := 0;
         --  How many Open_Record/Open_Array/Open_Task/Open_Protected
         --  calls are currently active, nested one inside another,
         --  with no matching Close yet. Incremented by each of those
         --  calls and decremented by Close; see Pushed_At_Depth above.

         Frames : aliased Frame_Array;
         --  Inline storage for the first Max_Inline_Depth array
         --  scopes; see Top below and Ensure_Frame in the package
         --  body.

         Top : Frame_Access := null;
         --  The innermost array scope currently open, or null if none
         --  is. Set by Open_Array, to (per Ensure_Frame) either an
         --  element of Frames or an allocated Dim_Frame; restored by
         --  Close, per Pushed_At_Depth, to whatever it was before
         --  that Open_Array call.
      end record;

      --  Methods with real bodies in the package body:

      overriding procedure Put_Enumeration
        (Self       : in out Default_Formatter_Type;
         Buffer     : in out Text_Buffers.Root_Buffer_Type'Class;
         Type_Name  : Ada.Strings.UTF_Encoding.UTF_8_String;
         Value_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
         Value_Rep  : Long_Long_Long_Integer;
         Format     : Root_Formatter_Parameters'Class);

      overriding procedure Put_Boolean
        (Self   : in out Default_Formatter_Type;
         Buffer : in out Text_Buffers.Root_Buffer_Type'Class;
         Value  : Boolean;
         Format : Root_Formatter_Parameters'Class);

      overriding procedure Put_Integer_8
        (Self      : in out Default_Formatter_Type;
         Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
         Type_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
         Item      : Interfaces.Integer_8;
         Format    : Root_Formatter_Parameters'Class);

      overriding procedure Put_Integer_16
        (Self      : in out Default_Formatter_Type;
         Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
         Type_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
         Item      : Interfaces.Integer_16;
         Format    : Root_Formatter_Parameters'Class);

      overriding procedure Put_Integer_32
        (Self      : in out Default_Formatter_Type;
         Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
         Type_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
         Item      : Interfaces.Integer_32;
         Format    : Root_Formatter_Parameters'Class);

      overriding procedure Put_Integer_64
        (Self      : in out Default_Formatter_Type;
         Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
         Type_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
         Item      : Interfaces.Integer_64;
         Format    : Root_Formatter_Parameters'Class);

      overriding procedure Put_Integer_128
        (Self      : in out Default_Formatter_Type;
         Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
         Type_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
         Item      : Long_Long_Long_Integer;
         Format    : Root_Formatter_Parameters'Class);

      overriding procedure Put_Unsigned_8
        (Self      : in out Default_Formatter_Type;
         Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
         Type_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
         Item      : Interfaces.Unsigned_8;
         Format    : Root_Formatter_Parameters'Class);

      overriding procedure Put_Unsigned_16
        (Self      : in out Default_Formatter_Type;
         Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
         Type_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
         Item      : Interfaces.Unsigned_16;
         Format    : Root_Formatter_Parameters'Class);

      overriding procedure Put_Unsigned_32
        (Self      : in out Default_Formatter_Type;
         Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
         Type_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
         Item      : Interfaces.Unsigned_32;
         Format    : Root_Formatter_Parameters'Class);

      overriding procedure Put_Unsigned_64
        (Self      : in out Default_Formatter_Type;
         Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
         Type_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
         Item      : Interfaces.Unsigned_64;
         Format    : Root_Formatter_Parameters'Class);

      overriding procedure Put_Float_32
        (Self      : in out Default_Formatter_Type;
         Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
         Type_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
         Item      : Interfaces.IEEE_Float_32;
         Format    : Root_Formatter_Parameters'Class);

      overriding procedure Put_Float_64
        (Self      : in out Default_Formatter_Type;
         Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
         Type_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
         Item      : Interfaces.IEEE_Float_64;
         Format    : Root_Formatter_Parameters'Class);

      overriding procedure Open_Record
        (Self      : in out Default_Formatter_Type;
         Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
         Type_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
         Format    : Root_Formatter_Parameters'Class);

      overriding procedure List_Discriminant
        (Self   : in out Default_Formatter_Type;
         Buffer : in out Text_Buffers.Root_Buffer_Type'Class;
         Name   : Ada.Strings.UTF_Encoding.UTF_8_String;
         Format : Root_Formatter_Parameters'Class);

      overriding procedure List_Component
        (Self   : in out Default_Formatter_Type;
         Buffer : in out Text_Buffers.Root_Buffer_Type'Class;
         Name   : Ada.Strings.UTF_Encoding.UTF_8_String;
         Format : Root_Formatter_Parameters'Class);

      overriding procedure Close
        (Self   : in out Default_Formatter_Type;
         Buffer : in out Text_Buffers.Root_Buffer_Type'Class);

      overriding procedure Put_Address
        (Self      : in out Default_Formatter_Type;
         Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
         Type_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
         Item      : System.Address;
         Format    : Root_Formatter_Parameters'Class);

      overriding procedure Put_Access
        (Self      : in out Default_Formatter_Type;
         Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
         Type_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
         Item      : System.Storage_Elements.Storage_Array;
         Format    : Root_Formatter_Parameters'Class);

      overriding procedure Put_Null_Access
        (Self      : in out Default_Formatter_Type;
         Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
         Type_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
         Format    : Root_Formatter_Parameters'Class);

      overriding procedure Put_Unsigned_128
        (Self      : in out Default_Formatter_Type;
         Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
         Type_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
         Item      : System.Unsigned_Types.Long_Long_Long_Unsigned;
         Format    : Root_Formatter_Parameters'Class);

      --  Put_Big_Integer and Put_Big_Real are omitted;
      --  see abstract declarations above for the rationale.

      overriding procedure Put_Fixed_Point_8
        (Self              : in out Default_Formatter_Type;
         Buffer            : in out Text_Buffers.Root_Buffer_Type'Class;
         Type_Name         : Ada.Strings.UTF_Encoding.UTF_8_String;
         Value             : Interfaces.Integer_8;
         Scale_Numerator   : Interfaces.Integer_32;
         Scale_Denominator : Interfaces.Integer_32;
         Aft               : Natural;
         Format            : Root_Formatter_Parameters'Class);

      overriding procedure Put_Fixed_Point_16
        (Self              : in out Default_Formatter_Type;
         Buffer            : in out Text_Buffers.Root_Buffer_Type'Class;
         Type_Name         : Ada.Strings.UTF_Encoding.UTF_8_String;
         Value             : Interfaces.Integer_16;
         Scale_Numerator   : Interfaces.Integer_32;
         Scale_Denominator : Interfaces.Integer_32;
         Aft               : Natural;
         Format            : Root_Formatter_Parameters'Class);

      overriding procedure Put_Fixed_Point_32
        (Self              : in out Default_Formatter_Type;
         Buffer            : in out Text_Buffers.Root_Buffer_Type'Class;
         Type_Name         : Ada.Strings.UTF_Encoding.UTF_8_String;
         Value             : Interfaces.Integer_32;
         Scale_Numerator   : Interfaces.Integer_32;
         Scale_Denominator : Interfaces.Integer_32;
         Aft               : Natural;
         Format            : Root_Formatter_Parameters'Class);

      overriding procedure Put_Fixed_Point_64
        (Self              : in out Default_Formatter_Type;
         Buffer            : in out Text_Buffers.Root_Buffer_Type'Class;
         Type_Name         : Ada.Strings.UTF_Encoding.UTF_8_String;
         Value             : Interfaces.Integer_64;
         Scale_Numerator   : Interfaces.Integer_64;
         Scale_Denominator : Interfaces.Integer_64;
         Aft               : Natural;
         Format            : Root_Formatter_Parameters'Class);

      overriding procedure Put_Fixed_Point_128
        (Self              : in out Default_Formatter_Type;
         Buffer            : in out Text_Buffers.Root_Buffer_Type'Class;
         Type_Name         : Ada.Strings.UTF_Encoding.UTF_8_String;
         Value             : Long_Long_Long_Integer;
         Scale_Numerator   : Long_Long_Long_Integer;
         Scale_Denominator : Long_Long_Long_Integer;
         Aft               : Natural;
         Format            : Root_Formatter_Parameters'Class);

      overriding procedure Open_Array
        (Self      : in out Default_Formatter_Type;
         Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
         Type_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
         Format    : Root_Formatter_Parameters'Class);

      overriding procedure List_First
        (Self      : in out Default_Formatter_Type;
         Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
         Dimension : Integer;
         Format    : Root_Formatter_Parameters'Class);

      overriding procedure List_Last
        (Self      : in out Default_Formatter_Type;
         Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
         Dimension : Integer;
         Named     : Boolean;
         Format    : Root_Formatter_Parameters'Class);

      overriding procedure List_Components
        (Self   : in out Default_Formatter_Type;
         Buffer : in out Text_Buffers.Root_Buffer_Type'Class;
         Format : Root_Formatter_Parameters'Class) is null;

      overriding procedure List_Indexed_Components
        (Self   : in out Default_Formatter_Type;
         Buffer : in out Text_Buffers.Root_Buffer_Type'Class;
         Format : Root_Formatter_Parameters'Class) is null;

      overriding procedure Open_Protected
        (Self      : in out Default_Formatter_Type;
         Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
         Type_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
         Format    : Root_Formatter_Parameters'Class) is null;

      overriding procedure Open_Task
        (Self      : in out Default_Formatter_Type;
         Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
         Type_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
         Format    : Root_Formatter_Parameters'Class);

      overriding procedure Put
        (Self   : in out Default_Formatter_Type;
         Buffer : in out Text_Buffers.Root_Buffer_Type'Class;
         Item   : String;
         Format : Root_Formatter_Parameters'Class);

      overriding procedure Wide_Put
        (Self   : in out Default_Formatter_Type;
         Buffer : in out Text_Buffers.Root_Buffer_Type'Class;
         Item   : Wide_String;
         Format : Root_Formatter_Parameters'Class);

      overriding procedure Wide_Wide_Put
        (Self   : in out Default_Formatter_Type;
         Buffer : in out Text_Buffers.Root_Buffer_Type'Class;
         Item   : Wide_Wide_String;
         Format : Root_Formatter_Parameters'Class);

      overriding procedure Put_UTF_8
        (Self   : in out Default_Formatter_Type;
         Buffer : in out Text_Buffers.Root_Buffer_Type'Class;
         Item   : Ada.Strings.UTF_Encoding.UTF_8_String;
         Format : Root_Formatter_Parameters'Class);

      overriding procedure Wide_Put_UTF_16
        (Self   : in out Default_Formatter_Type;
         Buffer : in out Text_Buffers.Root_Buffer_Type'Class;
         Item   : Ada.Strings.UTF_Encoding.UTF_16_Wide_String;
         Format : Root_Formatter_Parameters'Class);

      overriding procedure New_Line
        (Self   : in out Default_Formatter_Type;
         Buffer : in out Text_Buffers.Root_Buffer_Type'Class;
         Format : Root_Formatter_Parameters'Class) is null;

      overriding procedure Open
        (Self   : in out Default_Formatter_Type;
         Buffer : in out Text_Buffers.Root_Buffer_Type'Class;
         Format : Root_Formatter_Parameters'Class) is null;

      type Default_Parameters_Type is new Root_Formatter_Parameters
        with null record;

      overriding function Create
        (Self   : in out Default_Parameters_Type;
         Format : String) return Default_Parameters_Type
      is (raise Program_Error with "not implemented");

   end Default_Formatting;

   Default_Formatter  : constant Root_Formatter_Type'Class :=
     Default_Formatting.Default_Formatter_Type'
       (First_Field => True, others => <>);

   Default_Parameters : constant Root_Formatter_Parameters'Class :=
     Default_Formatting.Default_Parameters_Type'(null record);

end Ada.Strings.Text_Formatters;
