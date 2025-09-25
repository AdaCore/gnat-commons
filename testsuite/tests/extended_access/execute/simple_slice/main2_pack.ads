package Main2_Pack is
   type My_Array is array (Integer range <>) of Integer;
   type My_Ext_Acc is access all My_Array with Extended_Access;
   type My_Reg_Acc is access all My_Array;

   procedure Check_Slice_Of_5 (Slc : My_Ext_Acc; E1, E2, E3, E4, E5 : Integer);

end Main2_Pack;
