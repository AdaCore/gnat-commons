package Pack is
   function Do_Stuff (I : Integer) return Integer;
private
   type T_A_Type_Regular;
   type Reg_Access is access all T_A_Type_Regular;

   type T_A_Type_Ext_Acc;
   type Reg_Ext_Access is access all T_A_Type_Ext_Acc with Extended_Access; -- ERROR: aspect "Extended_Access" only specifiable for access type having unconstrained array designated subtype
end Pack;
