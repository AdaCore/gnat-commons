with Ada.Text_IO; use Ada.Text_IO;
with Report;      use Report;

procedure Main2 is

   type My_Array is
     array (Integer range <>, Integer range <>, Integer range <>) of Integer;

   type Base_Ext_Acc is access all My_Array with Extended_Access;
   subtype My_Ext_Acc is Base_Ext_Acc;

   Some_Array_5 : aliased My_Array :=
    [[[5, 6, 7], [5, 6, 7], [5, 6, 7]],
     [[5, 6, 7], [5, 6, 7], [5, 6, 7]],
     [[5, 6, 7], [5, 6, 7], [5, 6, 7]]];

   Some_Other_Array_5 : aliased My_Array :=
     [[[8, 9, 10], [8, 9, 10], [8, 9, 10]],
      [[8, 9, 10], [8, 9, 10], [8, 9, 10]],
      [[8, 9, 10], [8, 9, 10], [8, 9, 10]]];

   Some_Ext_Access      : My_Ext_Acc := Some_Array_5'Access;
   Some_Base_Ext_Access : My_Ext_Acc := Some_Other_Array_5'Access;

begin
   for E of Some_Ext_Access.all loop
      Put_Line ("- " & E'Image);
   end loop;

   for E of Some_Base_Ext_Access.all loop
      Put_Line ("- " & E'Image);
   end loop;

   Some_Ext_Access.all := Some_Base_Ext_Access.all;

   for E of Some_Ext_Access.all loop
      Put_Line ("- " & E'Image);
   end loop;

   for E of Some_Base_Ext_Access.all loop
      Put_Line ("- " & E'Image);
   end loop;

   Report.Assert (Some_Array_5 (Some_Array_5'First(1), Some_Array_5'First(2), Some_Array_5'First(3)), 8);
   Report.Assert (Some_Array_5 (Some_Array_5'First(1)+1, Some_Array_5'First(2)+1, Some_Array_5'First(3)+1), 9);
   Report.Assert (Some_Array_5 (Some_Array_5'First(1)+2, Some_Array_5'First(2)+2, Some_Array_5'First(3)+2), 10);
end Main2;
