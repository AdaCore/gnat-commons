pragma Assertion_Level (Silver);
pragma Assertion_Level (Gold);
pragma Assertion_Policy (Silver => Check);
pragma Assertion_Policy (Gold => Ignore);

procedure Ghost is
   X1 : Natural := 0
   with Ghost => Silver;
   X2 : Natural := 0
   with Ghost => Gold;

   procedure Foo (A : in out Natural) with Ghost => Silver is
   begin
      A := A + 1;
   end Foo;

   procedure Bar (A : in out Natural) with Ghost => Gold is
   begin
      A := A + 1;
   end Bar;

   procedure Baz (A : Natural) with Ghost => Gold is
   begin
      null;
   end Baz;
begin

   --  Checked procedures can modify Ignored entities
   Foo (X1);
   Foo (X2); -- ERROR: incompatible assertion levels in effect

   --  Ignored procedures can only modify Ignored entities
   Bar (X1); -- ERROR: incompatible ghost policies in effect
   Bar (X2);

   Baz (X1);
   Baz (X2);
end Ghost;
