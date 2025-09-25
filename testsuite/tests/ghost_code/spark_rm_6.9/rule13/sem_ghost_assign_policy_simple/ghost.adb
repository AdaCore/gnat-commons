pragma Assertion_Level (Silver);
pragma Assertion_Policy (Silver => Check);
procedure Ghost is
   X1 : Natural with Ghost;
   X2 : Natural with Ghost => Silver;
begin
   X1 := 1;
   X2 := X1; -- ERROR: incompatible ghost policies in effect
   X2 := X2 + 1;
   pragma Assert (Silver => X2 > 0);
end Ghost;
