pragma Assertion_Level (Silver);
pragma Assertion_Level (Gold, Depends => Silver);
pragma Assertion_Policy (Silver => Check);
pragma Assertion_Policy (Gold => Ignore);
procedure Ghost is
   X : Natural with Ghost => Gold;
begin
   X := 1;

   pragma Assert (Silver => X > 0); -- ERROR: incompatible ghost policies in effect
end Ghost;
