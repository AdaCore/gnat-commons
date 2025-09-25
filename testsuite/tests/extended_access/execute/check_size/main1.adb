with Report;      use Report;
with System;

procedure Main1 is

   type My_Array is array (Integer range <>, Integer range <>) of Integer;
   type My_Ext_Acc is access all My_Array with Extended_Access;
   type My_Reg_Acc is access all My_Array;

begin

   --  Regular FAT pointer is 2*address size = 128
   Report.Assert (My_Reg_Acc'Object_Size, Standard'Address_Size * 2);

   --  The extended access is:
   --  - a pointer: address_size
   --  - each bound is 2 integer, so 4 * Integer'Size
   Report.Assert
     (My_Ext_Acc'Object_Size,
      Standard'Address_Size + Integer'Object_Size * 2 * 2);
end Main1;
