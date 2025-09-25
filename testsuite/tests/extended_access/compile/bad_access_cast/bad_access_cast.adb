procedure Bad_Access_Cast is

   type My_Array is array (Integer range <>) of Boolean;

   type My_Ext_Acc is access all My_Array with Extended_Access;
   type My_Reg_Acc is access all My_Array;

   Some_Regular_Access : My_Reg_Acc := new My_Array'(True, True);

   Some_Ext_Access : My_Ext_Acc;

begin
   Some_Ext_Access := My_Ext_Acc (Some_Regular_Access);
end Bad_Access_Cast;
