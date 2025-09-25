with Report;      use Report;
with Gen_Pack;

procedure Main is

   package Inst_Gen_Pack is new Gen_Pack (Boolean);
   Ext_Acc : Inst_Gen_Pack.My_Ext_Acc;

begin
   Inst_Gen_Pack.Init_Array (False);

   Inst_Gen_Pack.Set_Elem (1, True);
   Inst_Gen_Pack.Set_Elem (2, True);
   Inst_Gen_Pack.Set_Elem (3, True);

   Ext_Acc := Inst_Gen_Pack.Ret_Slice (1, 6);
   Report.Assert (Ext_Acc (1));
   Report.Assert (Ext_Acc (2));
   Report.Assert (Ext_Acc (3));

   Report.Assert (not Ext_Acc (4));
   Report.Assert (not Ext_Acc (5));
   Report.Assert (not Ext_Acc (6));

   Report.Assert (Ext_Acc'Length, 6);

end Main;
