with Report;      use Report;
with Gen_Pack;

procedure Main is

   type My_Index_T is
     (Frying_Pan, Table, Chair, Bed, House, Plane, Apple, Screwdriver);
   package Inst_Gen_Pack is new Gen_Pack (Boolean, My_Index_T, Frying_Pan, Screwdriver);
   Ext_Acc : Inst_Gen_Pack.My_Ext_Acc;

begin
   Inst_Gen_Pack.Init_Array (False);

   Inst_Gen_Pack.Set_Elem (Table, True);
   Inst_Gen_Pack.Set_Elem (Chair, True);
   Inst_Gen_Pack.Set_Elem (Bed, True);

   Ext_Acc := Inst_Gen_Pack.Ret_Slice (Table, Apple);
   Report.Assert (Ext_Acc (Table));
   Report.Assert (Ext_Acc (Chair));
   Report.Assert (Ext_Acc (Bed));

   Report.Assert (not Ext_Acc (House));
   Report.Assert (not Ext_Acc (Plane));
   Report.Assert (not Ext_Acc (Apple));

   Report.Assert (Ext_Acc'Length, 6);

end Main;
