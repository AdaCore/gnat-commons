with Ada.Text_IO; use Ada.Text_IO;
with Report;      use Report;

procedure Main1 is

   type My_Array is
     array (Integer range <>, Integer range <>, Integer range <>) of Integer;
   type Base_Ext_Acc is access all My_Array with Extended_Access;
   type My_Ext_Acc is new Base_Ext_Acc;

   type My_Reg_Acc is access all My_Array;

   Some_Array_3 : aliased My_Array := [[[1, 2, 3]]];
   Some_Array_5 : aliased My_Array := [[[5, 6, 7]]];

   Some_Regular_Access : My_Reg_Acc := Some_Array_3'Access;
   Some_Ext_Access     : My_Ext_Acc := Some_Array_5'Access;

begin
   --  1 pointer + 3*2 integer bounds
   Report.Assert
     (My_Ext_Acc'Object_Size,
      Standard'Address_Size + Integer'Object_Size * 2 * 3);

   Some_Regular_Access.all := Some_Ext_Access.all;

   Report.Assert (Some_Array_3 (Some_Array_3'First(1), Some_Array_3'First(2), Some_Array_3'First(3)), 5);
   Report.Assert
     (Some_Array_3 (Some_Array_3'First (1), Some_Array_3'First (2), Some_Array_3'First(3) +1), 6);
   Report.Assert
     (Some_Array_3 (Some_Array_3'First (1), Some_Array_3'First (2), Some_Array_3'First(3) + 2), 7);

   Report.Assert
     (My_Ext_Acc'Object_Size,
      Standard'Address_Size + Integer'Object_Size * 2 * 3);

   Report.Assert
     (Base_Ext_Acc'Object_Size,
      Standard'Address_Size + Integer'Object_Size * 2 * 3);

   Report.Assert
     (My_Reg_Acc'Object_Size,
     Standard'Address_Size * 2);
   end Main1;
