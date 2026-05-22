------------------------------------------------------------------------------
--                                                                          --
--                         GNAT RUN-TIME COMPONENTS                         --
--                                                                          --
--          A D A . S T R I N G S . T E X T _ F O R M A T T E R S           --
--                                                                          --
--                                 B o d y                                  --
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

with Ada.Unchecked_Deallocation;
with System.Address_Image;
with System.Arith_Double;
with System.Fore_F;
with System.Fore_Fixed_32;  use System.Fore_Fixed_32;
with System.Fore_Fixed_64;  use System.Fore_Fixed_64;
with System.Image_F;
with System.Img_Fixed_32;   use System.Img_Fixed_32;
with System.Img_Fixed_64;   use System.Img_Fixed_64;

package body Ada.Strings.Text_Formatters is

   package body Default_Formatting is

      function No_Leading_Space (S : String) return String;
      --  Strip the leading space that Ada's 'Image puts before
      --  non-negative numeric values.

      procedure Announce_Field
        (Self   : in out Default_Formatter_Type;
         Buffer : in out Text_Buffers.Root_Buffer_Type'Class;
         Name   : Ada.Strings.UTF_Encoding.UTF_8_String);
      --  Write a field name followed by " => ", prepending ", " if
      --  this is not the first field in the current record. Updates
      --  Self.First_Field.

      function No_Leading_Space (S : String) return String is
      begin
         if S'Length > 0 and then S (S'First) = ' ' then
            return S (S'First + 1 .. S'Last);
         else
            return S;
         end if;
      end No_Leading_Space;

      procedure Announce_Field
        (Self   : in out Default_Formatter_Type;
         Buffer : in out Text_Buffers.Root_Buffer_Type'Class;
         Name   : Ada.Strings.UTF_Encoding.UTF_8_String)
      is
      begin
         if not Self.First_Field then
            Buffer.Put (", ");
         end if;
         Buffer.Put (Name & " => ");
         Self.First_Field := False;
      end Announce_Field;

      ---------------------
      -- Put_Enumeration --
      ---------------------

      overriding procedure Put_Enumeration
        (Self       : in out Default_Formatter_Type;
         Buffer     : in out Text_Buffers.Root_Buffer_Type'Class;
         Type_Name  : Ada.Strings.UTF_Encoding.UTF_8_String;
         Value_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
         Value_Rep  : Long_Long_Long_Integer;
         Format     : Root_Formatter_Parameters'Class)
      is
         pragma Unreferenced (Self, Type_Name, Value_Rep, Format);
      begin
         Buffer.Put (Value_Name);
      end Put_Enumeration;

      -----------------
      -- Put_Boolean --
      -----------------

      overriding procedure Put_Boolean
        (Self   : in out Default_Formatter_Type;
         Buffer : in out Text_Buffers.Root_Buffer_Type'Class;
         Value  : Boolean;
         Format : Root_Formatter_Parameters'Class)
      is
         pragma Unreferenced (Self, Format);
      begin
         Buffer.Put (if Value then "True" else "False");
      end Put_Boolean;

      -------------------
      -- Put_Integer_8 --
      -------------------

      overriding procedure Put_Integer_8
        (Self      : in out Default_Formatter_Type;
         Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
         Type_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
         Item      : Interfaces.Integer_8;
         Format    : Root_Formatter_Parameters'Class)
      is
         pragma Unreferenced (Self, Type_Name, Format);
      begin
         Buffer.Put (No_Leading_Space (Item'Image));
      end Put_Integer_8;

      --------------------
      -- Put_Integer_16 --
      --------------------

      overriding procedure Put_Integer_16
        (Self      : in out Default_Formatter_Type;
         Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
         Type_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
         Item      : Interfaces.Integer_16;
         Format    : Root_Formatter_Parameters'Class)
      is
         pragma Unreferenced (Self, Type_Name, Format);
      begin
         Buffer.Put (No_Leading_Space (Item'Image));
      end Put_Integer_16;

      --------------------
      -- Put_Integer_32 --
      --------------------

      overriding procedure Put_Integer_32
        (Self      : in out Default_Formatter_Type;
         Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
         Type_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
         Item      : Interfaces.Integer_32;
         Format    : Root_Formatter_Parameters'Class)
      is
         pragma Unreferenced (Self, Type_Name, Format);
      begin
         Buffer.Put (No_Leading_Space (Item'Image));
      end Put_Integer_32;

      --------------------
      -- Put_Integer_64 --
      --------------------

      overriding procedure Put_Integer_64
        (Self      : in out Default_Formatter_Type;
         Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
         Type_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
         Item      : Interfaces.Integer_64;
         Format    : Root_Formatter_Parameters'Class)
      is
         pragma Unreferenced (Self, Type_Name, Format);
      begin
         Buffer.Put (No_Leading_Space (Item'Image));
      end Put_Integer_64;

      ---------------------
      -- Put_Integer_128 --
      ---------------------

      overriding procedure Put_Integer_128
        (Self      : in out Default_Formatter_Type;
         Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
         Type_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
         Item      : Long_Long_Long_Integer;
         Format    : Root_Formatter_Parameters'Class)
      is
         pragma Unreferenced (Self, Type_Name, Format);
      begin
         Buffer.Put (No_Leading_Space (Item'Image));
      end Put_Integer_128;

      --------------------
      -- Put_Unsigned_8 --
      --------------------

      overriding procedure Put_Unsigned_8
        (Self      : in out Default_Formatter_Type;
         Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
         Type_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
         Item      : Interfaces.Unsigned_8;
         Format    : Root_Formatter_Parameters'Class)
      is
         pragma Unreferenced (Self, Type_Name, Format);
      begin
         Buffer.Put (No_Leading_Space (Item'Image));
      end Put_Unsigned_8;

      ---------------------
      -- Put_Unsigned_16 --
      ---------------------

      overriding procedure Put_Unsigned_16
        (Self      : in out Default_Formatter_Type;
         Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
         Type_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
         Item      : Interfaces.Unsigned_16;
         Format    : Root_Formatter_Parameters'Class)
      is
         pragma Unreferenced (Self, Type_Name, Format);
      begin
         Buffer.Put (No_Leading_Space (Item'Image));
      end Put_Unsigned_16;

      ---------------------
      -- Put_Unsigned_32 --
      ---------------------

      overriding procedure Put_Unsigned_32
        (Self      : in out Default_Formatter_Type;
         Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
         Type_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
         Item      : Interfaces.Unsigned_32;
         Format    : Root_Formatter_Parameters'Class)
      is
         pragma Unreferenced (Self, Type_Name, Format);
      begin
         Buffer.Put (No_Leading_Space (Item'Image));
      end Put_Unsigned_32;

      ---------------------
      -- Put_Unsigned_64 --
      ---------------------

      overriding procedure Put_Unsigned_64
        (Self      : in out Default_Formatter_Type;
         Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
         Type_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
         Item      : Interfaces.Unsigned_64;
         Format    : Root_Formatter_Parameters'Class)
      is
         pragma Unreferenced (Self, Type_Name, Format);
      begin
         Buffer.Put (No_Leading_Space (Item'Image));
      end Put_Unsigned_64;

      ----------------------
      -- Put_Unsigned_128 --
      ----------------------

      overriding procedure Put_Unsigned_128
        (Self      : in out Default_Formatter_Type;
         Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
         Type_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
         Item      : System.Unsigned_Types.Long_Long_Long_Unsigned;
         Format    : Root_Formatter_Parameters'Class)
      is
         pragma Unreferenced (Self, Type_Name, Format);
      begin
         Buffer.Put (No_Leading_Space (Item'Image));
      end Put_Unsigned_128;

      ------------------
      -- Put_Float_32 --
      ------------------

      overriding procedure Put_Float_32
        (Self      : in out Default_Formatter_Type;
         Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
         Type_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
         Item      : Interfaces.IEEE_Float_32;
         Format    : Root_Formatter_Parameters'Class)
      is
         pragma Unreferenced (Self, Type_Name, Format);
      begin
         Buffer.Put (No_Leading_Space (Item'Image));
      end Put_Float_32;

      ------------------
      -- Put_Float_64 --
      ------------------

      overriding procedure Put_Float_64
        (Self      : in out Default_Formatter_Type;
         Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
         Type_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
         Item      : Interfaces.IEEE_Float_64;
         Format    : Root_Formatter_Parameters'Class)
      is
         pragma Unreferenced (Self, Type_Name, Format);
      begin
         Buffer.Put (No_Leading_Space (Item'Image));
      end Put_Float_64;

      -----------------
      -- Put_Address --
      -----------------

      overriding procedure Put_Address
        (Self      : in out Default_Formatter_Type;
         Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
         Type_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
         Item      : System.Address;
         Format    : Root_Formatter_Parameters'Class)
      is
         pragma Unreferenced (Self, Type_Name, Format);
      begin
         --  The caller already handles the null case (emitting "null").
         --  Here Item is always a non-null address; format as Ada hex literal.
         Buffer.Put ("16#" & System.Address_Image (Item) & "#");
      end Put_Address;

      ----------------
      -- Put_Access --
      ----------------

      overriding procedure Put_Access
        (Self      : in out Default_Formatter_Type;
         Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
         Type_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
         Item      : System.Storage_Elements.Storage_Array;
         Format    : Root_Formatter_Parameters'Class)
      is
         pragma Unreferenced (Self, Type_Name, Format);

         use type System.Storage_Elements.Storage_Element;

         pragma Compile_Time_Error
           (System.Storage_Unit /= 8,
            "Put_Access assumes a Storage_Element is exactly two hex " &
            "digits (8 bits); rewrite for a target with a wider " &
            "Storage_Unit");

         Hex_Digits : constant
           array (System.Storage_Elements.Storage_Element range 0 .. 15)
             of Character := "0123456789ABCDEF";

         Result : String (1 .. 2 * Item'Length);
         Idx    : Positive := 1;
      begin
         --  The caller already handles the null case (emitting "null").
         --  Here Item holds the raw bytes of a non-null access-to-
         --  subprogram or access-to-protected-subprogram value (see
         --  Exp_Put_Image); its size and layout are not otherwise known
         --  to this formatter, so render it as an Ada hex literal, same
         --  convention as Put_Address, just with more digits.

         for B of Item loop
            Result (Idx)     := Hex_Digits (B / 16);
            Result (Idx + 1) := Hex_Digits (B mod 16);
            Idx := Idx + 2;
         end loop;

         Buffer.Put ("16#" & Result & "#");
      end Put_Access;

      ---------------------
      -- Put_Null_Access --
      ---------------------

      overriding procedure Put_Null_Access
        (Self      : in out Default_Formatter_Type;
         Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
         Type_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
         Format    : Root_Formatter_Parameters'Class)
      is
         pragma Unreferenced (Type_Name);
      begin
         Self.Put_UTF_8 (Buffer, "null", Format);
      end Put_Null_Access;

      -----------------
      -- Open_Record --
      -----------------

      overriding procedure Open_Record
        (Self      : in out Default_Formatter_Type;
         Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
         Type_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
         Format    : Root_Formatter_Parameters'Class)
      is
         pragma Unreferenced (Type_Name, Format);
      begin
         Self.Open_Depth := Self.Open_Depth + 1;
         Buffer.Put ("(");
         Self.First_Field := True;
      end Open_Record;

      -----------------------
      -- List_Discriminant --
      -----------------------

      overriding procedure List_Discriminant
        (Self   : in out Default_Formatter_Type;
         Buffer : in out Text_Buffers.Root_Buffer_Type'Class;
         Name   : Ada.Strings.UTF_Encoding.UTF_8_String;
         Format : Root_Formatter_Parameters'Class)
      is
         pragma Unreferenced (Format);
      begin
         Announce_Field (Self, Buffer, Name);
      end List_Discriminant;

      --------------------
      -- List_Component --
      --------------------

      overriding procedure List_Component
        (Self   : in out Default_Formatter_Type;
         Buffer : in out Text_Buffers.Root_Buffer_Type'Class;
         Name   : Ada.Strings.UTF_Encoding.UTF_8_String;
         Format : Root_Formatter_Parameters'Class)
      is
         pragma Unreferenced (Format);
      begin
         Announce_Field (Self, Buffer, Name);
      end List_Component;

      procedure Free_Overflow is new Ada.Unchecked_Deallocation
        (Overflow_Dims, Overflow_Access);

      procedure Free_Frame is new Ada.Unchecked_Deallocation
        (Dim_Frame, Frame_Access);

      ----------------------
      -- Ensure_Overflow --
      ----------------------

      procedure Ensure_Overflow (Frame : in out Dim_Frame; Through : Positive);
      --  Grows Frame.Overflow, if needed, so that dimension Through
      --  (> Max_Array_Dim) has a slot, doubling its Extra_Count (or
      --  starting at 1, if Frame.Overflow is still null) until it is
      --  enough, and preserving already-recorded state.

      procedure Ensure_Overflow (Frame : in out Dim_Frame; Through : Positive)
      is
         Needed  : constant Positive := Through - Max_Array_Dim;
         New_Cnt : Positive :=
           (if Frame.Overflow = null then 1 else Frame.Overflow.Extra_Count);
         New_Overflow : Overflow_Access;
      begin
         if Frame.Overflow /= null
           and then Frame.Overflow.Extra_Count >= Needed
         then
            return;
         end if;

         while New_Cnt < Needed loop
            New_Cnt := New_Cnt * 2;
         end loop;

         New_Overflow := new Overflow_Dims (Extra_Count => New_Cnt);

         if Frame.Overflow /= null then
            New_Overflow.Paren_Open (1 .. Frame.Overflow.Extra_Count) :=
              Frame.Overflow.Paren_Open;
            New_Overflow.Saved_First (1 .. Frame.Overflow.Extra_Count) :=
              Frame.Overflow.Saved_First;
            Free_Overflow (Frame.Overflow);
         end if;

         Frame.Overflow := New_Overflow;
      end Ensure_Overflow;

      --------------
      -- Dim_Open --
      --------------

      function Dim_Open (Frame : Dim_Frame; D : Positive) return Boolean;
      --  Whether dimension D's '(' (see Cur_Dim's declaration in the
      --  spec) is currently open in Frame. False for a dimension
      --  beyond Max_Array_Dim that Frame.Overflow has no slot for,
      --  since a dimension can only be open once Set_Dim_Open has
      --  given it one.

      function Dim_Open (Frame : Dim_Frame; D : Positive) return Boolean is
      begin
         if D <= Max_Array_Dim then
            return Frame.Paren_Open (D);
         elsif Frame.Overflow = null
           or else D - Max_Array_Dim > Frame.Overflow.Extra_Count
         then
            return False;
         else
            return Frame.Overflow.Paren_Open (D - Max_Array_Dim);
         end if;
      end Dim_Open;

      ------------------
      -- Set_Dim_Open --
      ------------------

      procedure Set_Dim_Open
        (Frame : in out Dim_Frame; D : Positive; First_Field : Boolean);
      --  Records dimension D's '(' as open in Frame, saving
      --  First_Field (the formatter's current First_Field) to be
      --  restored (by Close_Nested_Parens) when it closes. Grows
      --  Frame.Overflow first, via Ensure_Overflow, if needed.

      procedure Set_Dim_Open
        (Frame : in out Dim_Frame; D : Positive; First_Field : Boolean)
      is
      begin
         if D <= Max_Array_Dim then
            Frame.Saved_First (D) := First_Field;
            Frame.Paren_Open (D)  := True;
         else
            Ensure_Overflow (Frame, D);
            Frame.Overflow.Saved_First (D - Max_Array_Dim) := First_Field;
            Frame.Overflow.Paren_Open (D - Max_Array_Dim)  := True;
         end if;
      end Set_Dim_Open;

      --------------------------
      -- Close_Nested_Parens --
      --------------------------

      procedure Close_Nested_Parens
        (Self    : in out Default_Formatter_Type;
         Buffer  : in out Text_Buffers.Root_Buffer_Type'Class;
         Down_To : Natural);
      --  Close any '(' opened, per Dim_Open, in Self.Top (the
      --  current array scope's own frame -- never an enclosing
      --  array's, reached through a record or a further array; see
      --  Dim_Frame in the spec), for a dimension deeper than Down_To
      --  (see Cur_Dim's declaration in the spec), deepest first,
      --  restoring First_Field from the corresponding Saved_First as
      --  each one closes. Called from List_First with Down_To set to
      --  the dimension being entered, and from Close with
      --  Down_To => 0 to close whatever is left open when the array
      --  itself ends. Self.Top is never null when this is called.

      procedure Close_Nested_Parens
        (Self    : in out Default_Formatter_Type;
         Buffer  : in out Text_Buffers.Root_Buffer_Type'Class;
         Down_To : Natural)
      is
         Top_Dim : constant Natural :=
           (if Self.Top.Overflow = null then Max_Array_Dim
            else Max_Array_Dim + Self.Top.Overflow.Extra_Count);
      begin
         for D in reverse Down_To + 1 .. Top_Dim loop
            if Dim_Open (Self.Top.all, D) then
               Buffer.Put (")");
               Self.First_Field :=
                 (if D <= Max_Array_Dim
                  then Self.Top.Saved_First (D)
                  else Self.Top.Overflow.Saved_First (D - Max_Array_Dim));

               if D <= Max_Array_Dim then
                  Self.Top.Paren_Open (D) := False;
               else
                  Self.Top.Overflow.Paren_Open (D - Max_Array_Dim) := False;
               end if;
            end if;
         end loop;
      end Close_Nested_Parens;

      -----------
      -- Close --
      -----------

      overriding procedure Close
        (Self   : in out Default_Formatter_Type;
         Buffer : in out Text_Buffers.Root_Buffer_Type'Class)
      is
         --  True when this call closes the array whose Open_Array
         --  pushed the current Self.Top, as opposed to some other
         --  (record, task, or protected) scope nested inside that
         --  array, which must leave Self.Top -- an enclosing array's
         --  own frame -- alone. Close is the single, shared closing
         --  primitive for every Open_* call, so this is the only
         --  place that can tell the two apart.
         Is_Array_Close : constant Boolean :=
           Self.Top /= null
             and then Self.Top.Pushed_At_Depth = Self.Open_Depth;
      begin
         if Is_Array_Close then
            Close_Nested_Parens (Self, Buffer, Down_To => 0);
         end if;

         Buffer.Put (")");

         --  Mark the enclosing slot (record component, array element, or
         --  top-level value) as processed, mirroring List_Last, so the
         --  next Announce_Field or List_First adds the expected separator.
         --  Without this, a record component or array element that closes
         --  with no fields/elements of its own (e.g. a zero-length array)
         --  would leave First_Field at the True it was reset to on entry
         --  (by Open_Record/Open_Array), wrongly suppressing the separator
         --  before whatever follows it.
         Self.First_Field := False;

         if Is_Array_Close then
            declare
               Old_Top : Frame_Access := Self.Top;
            begin
               Free_Overflow (Old_Top.Overflow);
               Self.Top := Old_Top.Enclosing;

               if Self.Open_Depth > Max_Inline_Depth then
                  Free_Frame (Old_Top);
               end if;
            end;
         end if;

         Self.Open_Depth := Self.Open_Depth - 1;
      end Close;

      ---------------
      -- Open_Task --
      ---------------

      overriding procedure Open_Task
        (Self      : in out Default_Formatter_Type;
         Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
         Type_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
         Format    : Root_Formatter_Parameters'Class)
      is
         pragma Unreferenced (Type_Name, Format);
      begin
         Self.Open_Depth := Self.Open_Depth + 1;
         Buffer.Put ("(task ");
         Self.First_Field := False;
      end Open_Task;

      ----------------
      -- Open_Array --
      ----------------

      overriding procedure Open_Array
        (Self      : in out Default_Formatter_Type;
         Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
         Type_Name : Ada.Strings.UTF_Encoding.UTF_8_String;
         Format    : Root_Formatter_Parameters'Class)
      is
         pragma Unreferenced (Type_Name, Format);
         New_Frame : Frame_Access;
      begin
         Self.Open_Depth := Self.Open_Depth + 1;

         --  Up to Max_Inline_Depth levels of array nesting use one of
         --  Self's own inline Frames, taking its address via
         --  Unchecked_Access rather than an allocator: Self, unlike
         --  New_Frame below, is not going anywhere until every array
         --  nested inside it -- including this one -- has closed.
         --  Only nesting deeper than that falls back to an allocator.

         if Self.Open_Depth <= Max_Inline_Depth then
            New_Frame := Self.Frames (Self.Open_Depth)'Unchecked_Access;
         else
            New_Frame := new Dim_Frame;
         end if;

         New_Frame.all :=
           (Enclosing       => Self.Top,
            Pushed_At_Depth => Self.Open_Depth,
            Cur_Dim         => 0,
            Pending_Named   => False,
            Paren_Open      => (others => False),
            Saved_First     => (others => True),
            Overflow        => null);
         Self.Top := New_Frame;

         Buffer.Put ("(");
         Self.First_Field := True;
      end Open_Array;

      ----------------
      -- List_First --
      ----------------

      overriding procedure List_First
        (Self      : in out Default_Formatter_Type;
         Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
         Dimension : Integer;
         Format    : Root_Formatter_Parameters'Class)
      is
         pragma Unreferenced (Format);
      begin
         --  Close whatever nested dimension levels were opened below
         --  (see Cur_Dim's declaration in the spec) and are now done,
         --  since control has returned to Dimension or shallower.

         Close_Nested_Parens (Self, Buffer, Down_To => Dimension);

         --  If the dimension immediately enclosing this one just closed
         --  a named key (Pending_Named), this dimension is that key's
         --  value, and needs its own nested '(' ... ')': without one,
         --  the comma check below would misread First_Field, which
         --  List_Last (Named => True) just set for the enclosing
         --  dimension's key/value separator, as if a sibling of this
         --  dimension had already been printed.

         if Dimension = Self.Top.Cur_Dim + 1 and then Self.Top.Pending_Named
         then
            Buffer.Put ("(");
            Set_Dim_Open (Self.Top.all, Dimension, Self.First_Field);
            Self.First_Field := True;
         end if;

         Self.Top.Pending_Named := False;
         Self.Top.Cur_Dim        := Dimension;

         if not Self.First_Field then
            Buffer.Put (", ");
         end if;

         --  Reset to True so that the first element of any inner dimension
         --  does not receive a spurious separator. List_Last resets to False
         --  after the element (and any nested elements) are processed.
         Self.First_Field := True;
      end List_First;

      ---------------
      -- List_Last --
      ---------------

      overriding procedure List_Last
        (Self      : in out Default_Formatter_Type;
         Buffer    : in out Text_Buffers.Root_Buffer_Type'Class;
         Dimension : Integer;
         Named     : Boolean;
         Format    : Root_Formatter_Parameters'Class)
      is
         pragma Unreferenced (Dimension, Format);
      begin
         --  Mark this slot as processed so the next List_First at this
         --  (or an outer) dimension adds the expected separator.
         Self.First_Field := False;

         --  Record whether this dimension's value (about to follow) needs
         --  its own nested paren, per List_First's Dimension = Cur_Dim + 1
         --  check above.
         Self.Top.Pending_Named := Named;

         --  For an enumeration-indexed dimension, this call follows the
         --  index value's To_String; emit " => " here so the element
         --  value follows immediately.
         if Named then
            Buffer.Put (" => ");
         end if;
      end List_Last;

      -----------------------
      -- Put_Fixed_Point_* --
      -----------------------

      --  Generic implementation using exact scaled-integer arithmetic
      --  (System.Image_F), the same algorithm ordinary fixed-point 'Image
      --  uses -- no floating point is involved, so no precision is lost
      --  for large Value or for a Small that is not exactly representable
      --  in binary. This is why Image_F and Fore_F (and the ready-made
      --  Img_Fixed_32/64 and Fore_Fixed_32/64 wrappers used below) are
      --  Preelaborate/Pure: Ada.Strings.Text_Formatters is itself
      --  Preelaborate, and its body may only depend on other
      --  preelaborated units.
      --
      --  The output format is "-<int>.<frac>" where <int> is the integer
      --  part and <frac> has Aft digits, consistent with fixed-point
      --  'Image but without a leading space. Aft is the caller's (compile
      --  time computed) Aft'Attribute value for the type, the same value
      --  'Image itself uses, so the number of fractional digits printed
      --  here always matches 'Image exactly.

      generic
         type Int_Type is range <>;
         with procedure Image_Fixed
           (V    : Int_Type;
            S    : in out String;
            P    : out Natural;
            Num  : Int_Type;
            Den  : Int_Type;
            For0 : Natural;
            Aft0 : Natural);
         with function Fore_Fixed
           (Lo, Hi, Num, Den : Int_Type; Scale : Integer) return Natural;
      procedure Put_Fixed_Impl
        (Self              : in out Default_Formatter_Type;
         Buffer            : in out Text_Buffers.Root_Buffer_Type'Class;
         Type_Name         : Ada.Strings.UTF_Encoding.UTF_8_String;
         Value             : Int_Type;
         Scale_Numerator   : Int_Type;
         Scale_Denominator : Int_Type;
         Aft               : Natural;
         Format            : Root_Formatter_Parameters'Class);

      procedure Put_Fixed_Impl
        (Self              : in out Default_Formatter_Type;
         Buffer            : in out Text_Buffers.Root_Buffer_Type'Class;
         Type_Name         : Ada.Strings.UTF_Encoding.UTF_8_String;
         Value             : Int_Type;
         Scale_Numerator   : Int_Type;
         Scale_Denominator : Int_Type;
         Aft               : Natural;
         Format            : Root_Formatter_Parameters'Class)
      is
         pragma Unreferenced (Self, Type_Name, Format);

         --  Image_Fixed and Fore_Fixed require Num and Den in negative
         --  canonical form (the same convention Exp_Attr's expansion of
         --  the 'Fore attribute uses for these same routines), so that
         --  Value can reach Int_Type'First without overflow when negated
         --  internally.

         Num : constant Int_Type := -Scale_Numerator;
         Den : constant Int_Type := -Scale_Denominator;

         function Compute_Scale return Integer;
         --  Smallest N <= 0 such that 10**N * (Scale_Numerator /
         --  Scale_Denominator) >= 1, computed with exact integer division
         --  (rather than the Ureal division Exp_Attr's expansion of the
         --  'Fore attribute uses for the same computation) to avoid
         --  overflow: Scale_Numerator / 10 >= Dv is equivalent to
         --  Scale_Numerator >= 10 * Dv for positive integers, without
         --  ever forming the possibly-overflowing product.

         function Compute_Scale return Integer is
            Sc : Integer  := 0;
            Dv : Int_Type := Scale_Denominator;
         begin
            while Scale_Numerator / 10 >= Dv loop
               Dv := Dv * 10;
               Sc := Sc - 1;
            end loop;
            return Sc;
         end Compute_Scale;

         --  For0: the Fore value Image_Fixed's internal scaled-divide
         --  needs to avoid overflow, computed here for the full range of
         --  Int_Type rather than the bounds of the original fixed-point
         --  subtype. Those bounds are both unavailable (Value has already
         --  been converted to Int_Type by the caller) and the wrong thing
         --  to use even if they were available: To_String, like 'Image and
         --  'Put_Image, is defined on the type, not on the nominal subtype
         --  of the object being formatted, so its result must not vary
         --  between two subtypes of the same type. Using a wider-than-
         --  necessary Fore only costs extra internal precision-computation
         --  rounds; it does not affect the digits ultimately printed (For0
         --  feeds only into Set_Image_Fixed's scaling exponent, not into
         --  the separate Fore/Aft pair that controls the output width).

         For0 : constant Natural :=
           Fore_Fixed
             (Int_Type'First, Int_Type'Last, Num, Den, Compute_Scale);

         Buf : String (1 .. 500);
         P   : Natural;

      begin
         Image_Fixed (Value, Buf, P, Num, Den, For0, Aft);
         Buffer.Put (No_Leading_Space (Buf (1 .. P)));
      end Put_Fixed_Impl;

      procedure Put_Fixed_32 is new Put_Fixed_Impl
        (Interfaces.Integer_32, Image_Fixed32, Fore_Fixed32);
      procedure Put_Fixed_64 is new Put_Fixed_Impl
        (Interfaces.Integer_64, Image_Fixed64, Fore_Fixed64);

      --  128-bit: instantiate Arith_Double/Image_F/Fore_F directly over
      --  Long_Long_Long_Integer, rather than using System.Arith_128 (via
      --  Interfaces.Integer_128) as the 32/64-bit cases use the
      --  Arith_32/64-based Img_Fixed_32/64/Fore_Fixed_32/64 wrappers.
      --  System.Arith_128 and the ready-made Img_Fixed_128/Fore_Fixed_128
      --  wrappers are omitted from the runtime build on targets without
      --  128-bit hardware (see GNATRTL_128BIT_OBJS in Makefile.rtl), so
      --  Ada.Strings.Text_Formatters -- built unconditionally on every
      --  target -- cannot depend on them. Long_Long_Long_Integer itself
      --  has no such restriction: it is always available, sized to
      --  whatever the target's actual maximum integer size is (64 or
      --  128), so this instantiation always compiles and links.
      --
      --  It is only arithmetically correct when Long_Long_Long_Integer is
      --  genuinely 128 bits (matching System.Arith_128's own 128-into-64
      --  split exactly, just spelled directly in terms of
      --  Long_Long_Long_Integer instead of Interfaces.Integer_128). When
      --  Long_Long_Long_Integer is only 64 bits, this instantiation's
      --  double/half size ratio is wrong and Put_Fixed_Point_128 (below)
      --  never calls it, delegating to Put_Fixed_64 instead, which is
      --  exact in that case since nothing wider than 64 bits could exist
      --  there anyway.

      use Interfaces;
      use System.Unsigned_Types;

      package LLL_Arith_As_128 is new System.Arith_Double
        (Long_Long_Long_Integer, Long_Long_Long_Unsigned,
         Interfaces.Unsigned_64);

      package Image_F_As_128 is new
        System.Image_F
          (Long_Long_Long_Integer, LLL_Arith_As_128.Scaled_Divide);
      package Fore_F_As_128 is new
        System.Fore_F
          (Long_Long_Long_Integer, LLL_Arith_As_128.Scaled_Divide);

      procedure Put_Fixed_128 is new Put_Fixed_Impl
        (Long_Long_Long_Integer,
         Image_F_As_128.Image_Fixed, Fore_F_As_128.Fore_Fixed);

      --  8-bit and 16-bit: widen to 32-bit (no separate Image_Fixed8/16)

      overriding procedure Put_Fixed_Point_8
        (Self              : in out Default_Formatter_Type;
         Buffer            : in out Text_Buffers.Root_Buffer_Type'Class;
         Type_Name         : Ada.Strings.UTF_Encoding.UTF_8_String;
         Value             : Interfaces.Integer_8;
         Scale_Numerator   : Interfaces.Integer_32;
         Scale_Denominator : Interfaces.Integer_32;
         Aft               : Natural;
         Format            : Root_Formatter_Parameters'Class)
      is
      begin
         Put_Fixed_32 (Self, Buffer, Type_Name,
                       Interfaces.Integer_32 (Value),
                       Scale_Numerator, Scale_Denominator,
                       Aft, Format);
      end Put_Fixed_Point_8;

      overriding procedure Put_Fixed_Point_16
        (Self              : in out Default_Formatter_Type;
         Buffer            : in out Text_Buffers.Root_Buffer_Type'Class;
         Type_Name         : Ada.Strings.UTF_Encoding.UTF_8_String;
         Value             : Interfaces.Integer_16;
         Scale_Numerator   : Interfaces.Integer_32;
         Scale_Denominator : Interfaces.Integer_32;
         Aft               : Natural;
         Format            : Root_Formatter_Parameters'Class)
      is
      begin
         Put_Fixed_32 (Self, Buffer, Type_Name,
                       Interfaces.Integer_32 (Value),
                       Scale_Numerator, Scale_Denominator,
                       Aft, Format);
      end Put_Fixed_Point_16;

      overriding procedure Put_Fixed_Point_32
        (Self              : in out Default_Formatter_Type;
         Buffer            : in out Text_Buffers.Root_Buffer_Type'Class;
         Type_Name         : Ada.Strings.UTF_Encoding.UTF_8_String;
         Value             : Interfaces.Integer_32;
         Scale_Numerator   : Interfaces.Integer_32;
         Scale_Denominator : Interfaces.Integer_32;
         Aft               : Natural;
         Format            : Root_Formatter_Parameters'Class)
      is
      begin
         Put_Fixed_32 (Self, Buffer, Type_Name,
                       Value, Scale_Numerator, Scale_Denominator,
                       Aft, Format);
      end Put_Fixed_Point_32;

      overriding procedure Put_Fixed_Point_64
        (Self              : in out Default_Formatter_Type;
         Buffer            : in out Text_Buffers.Root_Buffer_Type'Class;
         Type_Name         : Ada.Strings.UTF_Encoding.UTF_8_String;
         Value             : Interfaces.Integer_64;
         Scale_Numerator   : Interfaces.Integer_64;
         Scale_Denominator : Interfaces.Integer_64;
         Aft               : Natural;
         Format            : Root_Formatter_Parameters'Class)
      is
      begin
         Put_Fixed_64 (Self, Buffer, Type_Name,
                       Value, Scale_Numerator, Scale_Denominator,
                       Aft, Format);
      end Put_Fixed_Point_64;

      overriding procedure Put_Fixed_Point_128
        (Self              : in out Default_Formatter_Type;
         Buffer            : in out Text_Buffers.Root_Buffer_Type'Class;
         Type_Name         : Ada.Strings.UTF_Encoding.UTF_8_String;
         Value             : Long_Long_Long_Integer;
         Scale_Numerator   : Long_Long_Long_Integer;
         Scale_Denominator : Long_Long_Long_Integer;
         Aft               : Natural;
         Format            : Root_Formatter_Parameters'Class)
      is
      begin
         --  On a target where Long_Long_Long_Integer is only 64 bits,
         --  Put_Fixed_128's own arithmetic (see its instantiation above)
         --  would be wrong if called, so delegate to Put_Fixed_64
         --  instead; the conversion is exact, since Long_Long_Long_Integer
         --  cannot hold a value wider than 64 bits there in the first
         --  place.

         if Long_Long_Long_Integer'Size > Long_Long_Integer'Size then
            Put_Fixed_128
              (Self, Buffer, Type_Name,
               Value, Scale_Numerator, Scale_Denominator, Aft, Format);
         else
            Put_Fixed_64 (Self, Buffer, Type_Name,
                          Interfaces.Integer_64 (Value),
                          Interfaces.Integer_64 (Scale_Numerator),
                          Interfaces.Integer_64 (Scale_Denominator),
                          Aft, Format);
         end if;
      end Put_Fixed_Point_128;

      --  Put_Big_Integer and Put_Big_Real bodies are omitted;
      --  see a-sttefo.ads for the rationale.

      ---------
      -- Put --
      ---------

      overriding procedure Put
        (Self   : in out Default_Formatter_Type;
         Buffer : in out Text_Buffers.Root_Buffer_Type'Class;
         Item   : String;
         Format : Root_Formatter_Parameters'Class)
      is
         pragma Unreferenced (Self, Format);

         --  Enclose in double quotes, doubling embedded double quotes,
         --  same convention as System.Put_Images.Put_Image_String.

         Result : String (1 .. 2 * Item'Length + 2);
         Last   : Natural := 0;
      begin
         Last := Last + 1;
         Result (Last) := '"';

         for C of Item loop
            if C = '"' then
               Last := Last + 1;
               Result (Last) := '"';
            end if;
            Last := Last + 1;
            Result (Last) := C;
         end loop;

         Last := Last + 1;
         Result (Last) := '"';

         Buffer.Put (Result (1 .. Last));
      end Put;

      --------------
      -- Wide_Put --
      --------------

      overriding procedure Wide_Put
        (Self   : in out Default_Formatter_Type;
         Buffer : in out Text_Buffers.Root_Buffer_Type'Class;
         Item   : Wide_String;
         Format : Root_Formatter_Parameters'Class)
      is
         pragma Unreferenced (Self, Format);

         Result : Wide_String (1 .. 2 * Item'Length + 2);
         Last   : Natural := 0;
      begin
         Last := Last + 1;
         Result (Last) := '"';

         for C of Item loop
            if C = '"' then
               Last := Last + 1;
               Result (Last) := '"';
            end if;
            Last := Last + 1;
            Result (Last) := C;
         end loop;

         Last := Last + 1;
         Result (Last) := '"';

         Buffer.Wide_Put (Result (1 .. Last));
      end Wide_Put;

      -------------------
      -- Wide_Wide_Put --
      -------------------

      overriding procedure Wide_Wide_Put
        (Self   : in out Default_Formatter_Type;
         Buffer : in out Text_Buffers.Root_Buffer_Type'Class;
         Item   : Wide_Wide_String;
         Format : Root_Formatter_Parameters'Class)
      is
         pragma Unreferenced (Self, Format);

         Result : Wide_Wide_String (1 .. 2 * Item'Length + 2);
         Last   : Natural := 0;
      begin
         Last := Last + 1;
         Result (Last) := '"';

         for C of Item loop
            if C = '"' then
               Last := Last + 1;
               Result (Last) := '"';
            end if;
            Last := Last + 1;
            Result (Last) := C;
         end loop;

         Last := Last + 1;
         Result (Last) := '"';

         Buffer.Wide_Wide_Put (Result (1 .. Last));
      end Wide_Wide_Put;

      ---------------
      -- Put_UTF_8 --
      ---------------

      overriding procedure Put_UTF_8
        (Self   : in out Default_Formatter_Type;
         Buffer : in out Text_Buffers.Root_Buffer_Type'Class;
         Item   : Ada.Strings.UTF_Encoding.UTF_8_String;
         Format : Root_Formatter_Parameters'Class)
      is
         pragma Unreferenced (Self, Format);
      begin
         Buffer.Put_UTF_8 (Item);
      end Put_UTF_8;

      ---------------------
      -- Wide_Put_UTF_16 --
      ---------------------

      overriding procedure Wide_Put_UTF_16
        (Self   : in out Default_Formatter_Type;
         Buffer : in out Text_Buffers.Root_Buffer_Type'Class;
         Item   : Ada.Strings.UTF_Encoding.UTF_16_Wide_String;
         Format : Root_Formatter_Parameters'Class)
      is
         pragma Unreferenced (Self, Format);
      begin
         Buffer.Wide_Put_UTF_16 (Item);
      end Wide_Put_UTF_16;

   end Default_Formatting;

end Ada.Strings.Text_Formatters;
