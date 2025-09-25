with Ada.Text_IO; use Ada.Text_IO;
with Report;      use Report;

procedure Discr is

   type My_Array is array (Integer range <>) of Integer;

   type My_Ext_Acc is access all My_Array with Extended_Access;
   type My_Reg_Acc is access all My_Array;

   type My_Ext_Record (T: My_Ext_Acc) is record
      Field1 : My_Ext_Acc;
   end record;

   type My_Reg_Record is record
      Field1 : My_Reg_Acc;
   end record;

   Some_Reg_Rec : My_Reg_Record :=
     (Field1 => new My_Array'(11, 22, 33));

   Some_Ext_Rec : My_Ext_Record :=
     (T => new My_Array'(11, 22, 33), Field1 => new My_Array'(1, 2, 3));

begin
   for E of Some_Ext_Rec.Field1.all loop
      Put_Line ("- " & E'Image);
   end loop;

   Some_Reg_Rec.Field1.all := Some_Ext_Rec.Field1.all;

   for E of Some_Ext_Rec.Field1.all loop
      Put_Line ("- " & E'Image);
   end loop;

   Report.Assert (Some_Ext_Rec.Field1(Some_Ext_Rec.Field1'First), 1);
   Report.Assert (Some_Ext_Rec.Field1(Some_Ext_Rec.Field1'First + 1), 2);
   Report.Assert (Some_Ext_Rec.Field1(Some_Ext_Rec.Field1'First + 2), 3);

   Report.Assert (Some_Reg_Rec.Field1(Some_Reg_Rec.Field1'First), 1);
   Report.Assert (Some_Reg_Rec.Field1(Some_Reg_Rec.Field1'First + 1), 2);
   Report.Assert (Some_Reg_Rec.Field1(Some_Reg_Rec.Field1'First + 2), 3);
end Discr;
