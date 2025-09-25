procedure Main is
   type My_Array is
     array (Integer range <>, Integer range <>, Integer range <>) of Integer;
   type Base_Reg_Acc is access all My_Array;
   type My_Ext_Acc is new Base_Reg_Acc with Extended_Access; --  ERROR: aspect "Extended_Access" not specifiable for derived type
begin
   null;
end Main;
