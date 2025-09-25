with Report;      use Report;

procedure Main1 is

   type My_Array is array (Integer range <>) of Integer;
   type My_Ext_Acc is access all My_Array with Extended_Access;
   type My_Reg_Acc is access all My_Array;

   Some_Array_3 : aliased My_Array := [1, 2, 3];
   Some_Array_5 : aliased My_Array := [5, 6, 7];

   Some_Regular_Access : My_Reg_Acc := Some_Array_3'Access;
   Some_Ext_Access     : My_Ext_Acc := Some_Array_5'Access;

   Some_Slice       : My_Ext_Acc :=
     Some_Array_3 (Some_Array_3'First .. Some_Array_3'Last - 1)'Access;
   Some_Other_Slice : My_Ext_Acc;

begin

   --  Check initial slice is correct
   Report.Assert (Some_Slice (Some_Slice'First), 1);
   Report.Assert (Some_Slice (Some_Slice'First + 1), 2);
   Report.Assert (Some_Slice'Length, 2);

   --  Creates a new slice from a "regular" access type
   Some_Other_Slice :=
     Some_Regular_Access
       (Some_Regular_Access'First + 1 .. Some_Regular_Access'Last)'Access;

   --  Check the new slice is correct
   Report.Assert (Some_Other_Slice (Some_Other_Slice'First), 2);
   Report.Assert (Some_Other_Slice (Some_Other_Slice'First + 1), 3);
   Report.Assert (Some_Other_Slice'Length, 2);

   --  Modify the array pointed to by the regular access
   Some_Regular_Access.all := Some_Ext_Access.all;

   --  Check the slice is correct
   Report.Assert (Some_Other_Slice (Some_Other_Slice'First), 6);
   Report.Assert (Some_Other_Slice (Some_Other_Slice'First + 1), 7);
   Report.Assert (Some_Other_Slice'Length, 2);

   --  Modify the array from the first slice
   Some_Slice (Some_Slice'First) := 99;

   --  Check the slice is correct
   Report.Assert (Some_Slice (Some_Slice'First), 99);
   Report.Assert (Some_Slice (Some_Slice'First + 1), 6);
   Report.Assert (Some_Slice'Length, 2);
end Main1;
