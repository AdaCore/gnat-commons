pragma Assertion_Level (Silver);
pragma Assertion_Policy (Silver => Check);
procedure Ghost is
   X1 : Natural := 1 with Ghost => Silver;
begin
   X1 := X1 + 1;

   --  You cannot change the original policy for a ghost entity

   declare
      pragma Assertion_Policy (Silver => Ignore);
   begin
      X1 := X1 + 1; -- ERROR: incompatible ghost policies in effect
   end;
end Ghost;
