
with Ada.Text_IO; use Ada.Text_IO;
with Report;      use Report;

procedure Main1 is

   type My_Array is array (Integer range <>) of Integer;
   type My_Ext_Acc is access all My_Array with Extended_Access;
   type My_Reg_Acc is access all My_Array;

   Some_Array_3 : aliased My_Array := [1, 2, 3];
   Some_Array_5 : aliased My_Array := [5, 6, 7];

   Some_Regular_Access : My_Reg_Acc := Some_Array_3'Access;
   Some_Ext_Access     : My_Ext_Acc := Some_Array_5'Access;

begin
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
