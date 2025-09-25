with Ada.Text_IO; use Ada.Text_IO;
with Report;      use Report;

procedure Main1 is

   type My_Array is array (Integer range <>, Long_Integer range <>) of Integer;

   type My_Ext_Acc is access all My_Array with Extended_Access;
   type My_Reg_Acc is access all My_Array;

   Some_Regular_Access : My_Reg_Acc := new My_Array'((1, 2, 3), (4, 5, 6));
   Some_Ext_Access : My_Ext_Acc := new My_Array'((11, 22, 33), (44, 55, 66));

begin

   --  1 pointer + 2 integer bounds + 2 long_integer bounds
   Report.Assert
     (My_Ext_Acc'Object_Size,
      Standard'Address_Size + Integer'Object_Size * 2 + Long_Integer'Object_Size * 2);

   for E of Some_Regular_Access.all loop
      Put_Line ("- " & E'Image);
   end loop;

   for E of Some_Ext_Access.all loop
      Put_Line ("- " & E'Image);
   end loop;

   Some_Regular_Access.all := Some_Ext_Access.all;

   for E of Some_Regular_Access.all loop
      Put_Line ("- " & E'Image);
   end loop;

   for E of Some_Ext_Access.all loop
      Put_Line ("- " & E'Image);
   end loop;

   Report.Assert (Some_Regular_Access(Some_Regular_Access'First(1), Some_Regular_Access'First(2)), 11);
   Report.Assert (Some_Regular_Access(Some_Regular_Access'First(1), Some_Regular_Access'First(2) + 1), 22);
   Report.Assert (Some_Regular_Access(Some_Regular_Access'First(1), Some_Regular_Access'First(2) + 2), 33);

   Report.Assert (Some_Regular_Access(Some_Regular_Access'First(1) + 1, Some_Regular_Access'First(2)), 44);
   Report.Assert (Some_Regular_Access(Some_Regular_Access'First(1) + 1, Some_Regular_Access'First(2) + 1), 55);
   Report.Assert (Some_Regular_Access(Some_Regular_Access'First(1) + 1, Some_Regular_Access'First(2) + 2), 66);
end Main1;
