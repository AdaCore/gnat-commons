with Report;      use Report;

package body Main2_Pack is
   procedure Check_Slice_Of_5 (Slc : My_Ext_Acc; E1, E2, E3, E4, E5 : Integer)
   is
   begin
      Report.Assert (Slc'Length, 5);
      Report.Assert (Slc (Slc'First), E1);
      Report.Assert (Slc (Slc'First + 1), E2);
      Report.Assert (Slc (Slc'First + 2), E3);
      Report.Assert (Slc (Slc'First + 3), E4);
      Report.Assert (Slc (Slc'First + 4), E5);
   end Check_Slice_Of_5;
end Main2_Pack;
