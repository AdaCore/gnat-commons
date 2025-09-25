procedure Bad_Access_Cast_2 is

   type My_Array is array (Integer range <>) of Integer;

   type My_Ext_Acc is access all My_Array with Extended_Access;
   type My_Reg_Acc is access all My_Array;

   Some_Array_3 : aliased My_Array := [1, 2, 3];
   Some_Array_5 : aliased My_Array := [5, 6, 7];

   Some_Regular_Access : My_Reg_Acc;
   Some_Ext_Access : My_Ext_Acc := Some_Array_5'Access;

begin
   Some_Regular_Access := My_Reg_Acc (Some_Ext_Access); --  ERROR: cannot convert extended access value to non-extended access type
end Bad_Access_Cast_2;
