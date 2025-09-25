procedure Main is
   type My_Array is array (Integer range <>) of Boolean;
   type Base_Reg_Access is access all My_Array;
   subtype Ext_Access is Base_Reg_Access with Extended_Access; -- ERROR: aspect "Extended_Access" not specifiable for subtype
begin
   null;
end Main;
