with Ada.Streams; use Ada.Streams;
with System;

package Reader is
   type Item_Type is record
      First_Field  : Float;
      Second_Field : Float;
   end record;

   for Item_Type'Bit_Order use System.High_Order_First;
   for Item_Type'Scalar_Storage_Order use System.High_Order_First;

   for Item_Type use
     record
       First_Field at 0 range 0 .. 31;
       Second_Field at 4 range 0 .. 31;
     end record;

   --  Basic usage
   procedure Read_Binary
     (Stream : access Root_Stream_Type'Class; Item : out Item_type);
   for Item_Type'Read use Read_Binary;

   --  With some nesting
   type Nesting_Type is record
      Nested_Item : Item_Type;
   end record;

   procedure Read_Binary_No_Warning
     (Stream : access Root_Stream_Type'Class; Item : out Nesting_type);
   for Nesting_Type'Read use Read_Binary_No_Warning;

   --  Within an array type
   type Array_Type is array (Integer range <>) of Item_Type;

   procedure Read_Binary_Array_No_Warning
     (Stream : access Root_Stream_Type'Class; Item : out Array_type);
   for Array_Type'Read use Read_Binary_Array_No_Warning;

end Reader;
