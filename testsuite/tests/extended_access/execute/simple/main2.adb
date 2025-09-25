with Ada.Text_IO; use Ada.Text_IO;
with Report;      use Report;

procedure Main2 is

   type My_Array is array (Integer range <>) of Integer;
   type My_Ext_Acc is access all My_Array with Extended_Access;
   type My_Reg_Acc is access all My_Array;

   Some_Array_3 : aliased My_Array := [1, 2, 3];
   Some_Array_5 : aliased My_Array := [5, 6, 7];

   Some_Regular_Access : My_Reg_Acc := new My_Array'(1, 2, 3);
   Some_Ext_Access : My_Ext_Acc := new My_Array'(5, 6, 7);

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

   Report.Assert (Some_Regular_Access(Some_Regular_Access'First), 5);
   Report.Assert (Some_Regular_Access(Some_Regular_Access'First + 1), 6);
   Report.Assert (Some_Regular_Access(Some_Regular_Access'First + 2), 7);
end Main2;
