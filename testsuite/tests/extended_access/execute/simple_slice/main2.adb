with Report;      use Report;
with Main2_Pack;
procedure Main2 is
   Some_Array : aliased Main2_Pack.My_Array := [1235, 236, 3417, 123, 8787, 23, 8789, 8123,
      8, 2, 8932];
begin
   Main2_Pack.Check_Slice_Of_5 (
     Some_Array (Some_Array'First + 2 .. Some_Array'First + 2 + 4)'Unchecked_Access,

     Some_Array (Some_Array'First + 2),
     Some_Array (Some_Array'First + 3),
     Some_Array (Some_Array'First + 4),
     Some_Array (Some_Array'First + 5),
     Some_Array (Some_Array'First + 6));

end Main2;
