
with Ada.Text_IO; use Ada.Text_IO;
with Report;      use Report;

procedure Main1 is

   type My_Array is array (Integer range <>) of Integer;
   type Base_Ext_Acc is access all My_Array with Extended_Access;
   subtype My_Ext_Acc is Base_Ext_Acc;

   type My_Reg_Acc is access all My_Array;

   Some_Array_3 : aliased My_Array := [1, 2, 3];
   Some_Array_5 : aliased My_Array := [5, 6, 7];

   Some_Regular_Access : My_Reg_Acc := Some_Array_3'Access;
   Some_Ext_Access     : My_Ext_Acc := Some_Array_5'Access;

begin
   --  1 pointer + 2 integer bounds
   Report.Assert
     (Base_Ext_Acc'Object_Size,
      Standard'Address_Size + Integer'Object_Size * 2);

   Report.Assert
     (My_Ext_Acc'Object_Size,
      Standard'Address_Size + Integer'Object_Size * 2);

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

   Report.Assert (Some_Array_3 (Some_Array_3'First), 5);
   Report.Assert (Some_Array_3 (Some_Array_3'First + 1), 6);
   Report.Assert (Some_Array_3 (Some_Array_3'First + 2), 7);
end Main1;
