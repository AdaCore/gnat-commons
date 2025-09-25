pragma Assertion_Level (Silver);
pragma Assertion_Level (Gold);
pragma Assertion_Policy (Ghost => Ignore);
pragma Assertion_Policy (Silver => Check);
procedure Ghost is
   X1 : Natural with Ghost => Silver;
   X2 : Natural with Ghost;

   function Foo return Natural is (1) with Ghost => Silver;

   function Bar return Natural is (2) with Ghost;
begin
   --  Checked entities can modify Ignored entities
   X1 := Foo;
   X2 := Foo;

   --  Ignored entities can only modify other Ignored entities
   X1 := Bar; -- ERROR: incompatible ghost policies in effect
   X2 := Bar;
end Ghost;
