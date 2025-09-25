pragma Assertion_Level (Silver);
pragma Assertion_Level (Gold);
pragma Assertion_Policy (Silver => Ignore);
pragma Assertion_Policy (Gold => Check);

procedure Ghost is
   X1 : Natural := 2;
   pragma Ghost (True);
   X2 : Natural := 2;
   pragma Ghost (False);
   X3 : Natural := 2;
   pragma Ghost (Silver);
   X4 : Natural := 2;
   pragma Ghost (Static);

begin
   X1 := X2;
   X2 := X1; -- ERROR: ghost entity cannot appear in this context
   pragma Assert (Gold => X1 > 0); -- ERROR: incompatible ghost policies in effect
   pragma Assert (Gold => X2 > 0);
   pragma Assert (Gold => X3 > 0); -- ERROR: incompatible ghost policies in effect
   pragma Assert (Gold => X4 > 0); -- ERROR: incompatible ghost policies in effect
end Ghost;
