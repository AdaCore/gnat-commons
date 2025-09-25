with Pack;        use Pack;
with Ada.Unchecked_Deallocation;
with Ada.Text_IO; use Ada.Text_IO;
with Report;      use Report;

procedure Main is
   Ptr : My_Access;
begin
   --  1 pointer + 2 integer bounds
   Report.Assert
     (My_Access'Object_Size,
      Standard'Address_Size + Integer'Object_Size * 2);

   Ptr := Ret_Alloc;
   for E of Ptr.all loop
      Put_Line ("- " & E'Image);
   end loop;

   declare
      --  Adding this explicit deref as it was crashing at some point.
      Some_Array : My_Array := Ptr.all;
   begin
      for I in 0 .. 4 loop
         Report.Assert (Some_Array (Some_Array'First + I), I + 1);
      end loop;
   end;
end Main;
