package body Reader is
   procedure Read_Binary
     (Stream : access Root_Stream_Type'Class; Item : out Item_Type) is

      Tmp_stream :
        Ada.Streams.Stream_Element_Array (1 .. (Item_Type'Size + 7) / 8);
      for Tmp_stream'Address use Item'Address; -- WARNING: overlay changes scalar storage order
   begin
      Ada.Streams.Stream_Element_Array'Read (Stream, Tmp_stream);
   end Read_Binary;

   procedure Read_Binary_No_Warning
     (Stream : access Root_Stream_Type'Class; Item : out Nesting_Type) is

      Tmp_stream :
        Ada.Streams.Stream_Element_Array (1 .. (Item_Type'Size + 7) / 8);
      for Tmp_stream'Address use Item.Nested_Item'Address; -- WARNING: overlay changes scalar storage order
   begin
      Ada.Streams.Stream_Element_Array'Read (Stream, Tmp_stream);
   end Read_Binary_No_Warning;

   procedure Read_Binary_Array_No_Warning
     (Stream : access Root_Stream_Type'Class; Item : out Array_Type) is

      Tmp_stream :
        Ada.Streams.Stream_Element_Array (1 .. (Item_Type'Size + 7) / 8);
      for Tmp_stream'Address use Item(Item'First)'Address; -- WARNING: overlay changes scalar storage order
   begin
      Ada.Streams.Stream_Element_Array'Read (Stream, Tmp_stream);
   end Read_Binary_Array_No_Warning;

end Reader;
