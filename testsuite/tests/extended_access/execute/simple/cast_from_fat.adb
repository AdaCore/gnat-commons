with Report;      use Report;

procedure Cast_From_Fat is

   type My_Array is array (Integer range <>) of Boolean;

   type My_Ext_Acc is access all My_Array with Extended_Access;
   type My_Reg_Acc is access all My_Array;

   Some_Regular_Access : My_Reg_Acc := new My_Array'(True, True);

   Some_Ext_Access : My_Ext_Acc;

begin
   Some_Ext_Access := My_Ext_Acc (Some_Regular_Access);

   Report.Assert (Some_Regular_Access.all(Some_Regular_Access'First));
   Report.Assert (Some_Regular_Access.all(Some_Regular_Access'First + 1));

   Report.Assert (Some_Ext_Access(Some_Ext_Access'First));
   Report.Assert (Some_Ext_Access(Some_Ext_Access'First + 1));
end Cast_From_Fat;
