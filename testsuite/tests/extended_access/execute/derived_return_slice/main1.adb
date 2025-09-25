with Report;      use Report;
with Retslice;

procedure Main1 is
   Ret : Retslice.Ext_Access;

   L : constant Positive := 2;
   H : constant Positive := 5;

   L2 : constant Positive := 4;
   H2 : constant Positive := 9;
begin
   Ret := Retslice.Leak (L, H, True);

   --  1 pointer + 2 integer bounds
   Report.Assert
     (Retslice.Ext_Access'Object_Size,
      Standard'Address_Size + Integer'Object_Size * 2);

   Report.Assert (H - L + 1, Ret'Length);
   Report.Assert (L, Ret'First);
   Report.Assert (H, Ret'Last);

   for I in L .. H loop
      Report.Assert (Retslice.Lib_Array_1 (I), Ret (I));
   end loop;

   --  Recycle the variable, see if it gets correctly reset and it's not reusing
   --  previous data by error.
   Ret := Retslice.Leak (L2, H2, False);

   Report.Assert (H2 - L2 + 1, Ret'Length);
   Report.Assert (L2, Ret'First);
   Report.Assert (H2, Ret'Last);

   for I in L2 .. H2 loop
      Report.Assert
        (Retslice.Lib_Array_2 (I), Ret (I));
   end loop;
end Main1;
