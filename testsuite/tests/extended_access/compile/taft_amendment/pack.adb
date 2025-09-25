package body Pack is
   function Do_Stuff (I : Integer) return Integer is
   begin
      return I;
   end Do_Stuff;

   type T_A_Type_Regular is array (Integer range <>) of Boolean;
   type T_A_Type_Ext_Acc is array (Integer range <>) of Boolean;
end Pack;
