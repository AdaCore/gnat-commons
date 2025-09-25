
with Ada.Text_IO; use Ada.Text_IO;
with Report;      use Report;

with System;

procedure Simple_Aligned is

   type My_U8 is range 0 .. 255;
   for My_U8'alignment use 16;

   type My_Array is array (Integer range <>) of My_U8;
   type My_Ext_Acc is access all My_Array with Extended_Access;

   Some_Ext_Access : My_Ext_Acc := new My_Array'([1,2,3]);
begin
   --  1 pointer + 2 integer bounds
   Report.Assert
     (My_Ext_Acc'Object_Size,
      Standard'Address_Size + Integer'Object_Size * 2);

   Report.Assert (Integer (Some_Ext_Access (Some_Ext_Access'First)), 1);
   Report.Assert (Integer (Some_Ext_Access (Some_Ext_Access'First + 1)), 2);
   Report.Assert (Integer (Some_Ext_Access (Some_Ext_Access'First + 2)), 3);
end Simple_Aligned;
