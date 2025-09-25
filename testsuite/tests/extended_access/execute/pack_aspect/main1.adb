with Ada.Text_IO; use Ada.Text_IO;
with Report;      use Report;

procedure Main1 is

   package Pack is
      type My_Array is array (Long_Long_Integer range <>) of Boolean with Pack;
      type My_Ext_Acc is access all My_Array with Extended_Access;
      type My_Reg_Acc is access all My_Array;

      Some_Array_3 : aliased My_Array := [True, False, True];
      for Some_Array_3'Size use 8;

      Some_Array_5 : aliased My_Array := [False, True, False];
        for Some_Array_5'Size use 8;

      Some_Regular_Access : My_Reg_Acc := Some_Array_3'Access;
      Some_Ext_Access     : My_Ext_Acc := Some_Array_5'Access;
   end Pack;
   use Pack;

begin
   --  Checks pointer size. Only valid for 64-bits targets
   Report.Assert (Some_Ext_Access'Size, 64 + 64 + 64);
   Report.Assert (Some_Regular_Access'Size, 64 + 64);

   --  Checks data is really packed. Non packed would have 1 byte/Boolean
   Report.Assert (Some_Array_3'Size, 8);
   Report.Assert (Some_Array_5'Size, 8);

   --  S_A_3 := [T, F, T]
   --  S_A_5 := [F, T, F]

   --  False -> True
   Report.Assert (not Some_Ext_Access (Some_Ext_Access'First));
   Some_Ext_Access (Some_Ext_Access'First) := True;
   Report.Assert (Some_Ext_Access (Some_Ext_Access'First));

   --  S_A_3 := [T, F, T]
   --  S_A_5 := [T, T, F]

   --  True -> False
   Some_Ext_Access (Some_Ext_Access'First) :=
     Some_Regular_Access (Some_Regular_Access'First + 1);
   Report.Assert (not Some_Ext_Access (Some_Ext_Access'First));

   --  S_A_3 := [T, F, T]
   --  S_A_5 := [F, T, F]

   Report.Assert (Some_Regular_Access (Some_Regular_Access'First));

   Some_Regular_Access (Some_Regular_Access'First) :=
     Some_Ext_Access (Some_Ext_Access'First);
   Report.Assert (not Some_Regular_Access (Some_Regular_Access'First));

   --  S_A_3 := [F, F, T]
   --  S_A_5 := [F, T, F]

   declare
      Some_Array_Tmp : My_Array := Some_Regular_Access.all;
      --  S_A_T := [F, F, T]

   begin
      Report.Assert (not Some_Array_Tmp (Some_Array_Tmp'First));
      Report.Assert (not Some_Array_Tmp (Some_Array_Tmp'First + 1));
      Report.Assert (Some_Array_Tmp (Some_Array_Tmp'First + 2));
   end;

   declare
      Some_Array_Tmp : My_Array := Some_Ext_Access.all;
      --  S_A_T := [F, T, F]
   begin
      Report.Assert (not Some_Array_Tmp (Some_Array_Tmp'First));
      Report.Assert (Some_Array_Tmp (Some_Array_Tmp'First + 1));
      Report.Assert (not Some_Array_Tmp (Some_Array_Tmp'First + 2));
   end;
   Some_Array_5 :=  [True, True, True];

   --  S_A_3 := [F, F, T]
   --  S_A_5 := [T, T, T]

   Some_Ext_Access.all := [False, False, False];

   --  S_A_3 := [F, F, T]
   --  S_A_5 := [F, F, F]

   Report.Assert (not Some_Array_5 (Some_Array_5'First));
   Report.Assert (not Some_Array_5 (Some_Array_5'First + 1));
   Report.Assert (not Some_Array_5 (Some_Array_5'First + 2));

   Some_Ext_Access.all := Some_Regular_Access.all;

   --  S_A_3 := [F, F, T]
   --  S_A_5 := [T, F, T]

   Report.Assert (not Some_Array_3 (Some_Array_3'First));
   Report.Assert (not Some_Array_3 (Some_Array_3'First + 1));
   Report.Assert (Some_Array_3 (Some_Array_3'First + 2));

   Report.Assert (not Some_Array_5 (Some_Array_5'First));
   Report.Assert (not Some_Array_5 (Some_Array_5'First + 1));
   Report.Assert (Some_Array_5 (Some_Array_5'First + 2));
end Main1;
