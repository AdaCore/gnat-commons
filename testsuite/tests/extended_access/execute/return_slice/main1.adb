with Report;      use Report;
with Retslice;

procedure Main1 is
   Ret : Retslice.String_Access;

   L : constant Positive := 2;
   H : constant Positive := 5;

   L2 : constant Positive := 4;
   H2 : constant Positive := 9;
begin
   Ret := Retslice.Leak (L, H, True);

   --  1 pointer + 2 integer bounds
   Report.Assert
     (Retslice.String_Access'Object_Size,
      Standard'Address_Size + Positive'Base'Object_Size * 2);

   Report.Assert (Ret'Length, H - L + 1);
   Report.Assert (Ret'First, L);
   Report.Assert (Ret'Last, H);

   -- Don't check the actual string, as a failing compiler may print garbage
   for I in L .. H loop
      Report.Assert
        (Character'Pos (Retslice.Lib_String (I)), Character'Pos (Ret (I)));
   end loop;

   --  Recycle the variable, see if it gets correctly reset and it's not reusing
   --  previous data by error.
   Ret := Retslice.Leak (L2, H2, False);

   Report.Assert (Ret'Length, H2 - L2 + 1);
   Report.Assert (Ret'First, L2);
   Report.Assert (Ret'Last, H2);

   -- Don't check the actual string, as a failing compiler may print garbage
   for I in L2 .. H2 loop
      Report.Assert
        (Character'Pos (Ret (I)), Character'Pos (Retslice.Lib_String_2 (I)));
   end loop;
end Main1;
