pragma Assertion_Policy (Ghost => Check);

pragma Assertion_Level (X);
pragma Assertion_Policy (X => Ignore);

pragma Assertion_Level (True);
pragma Assertion_Policy (True => Ignore);

procedure Ghost is
   X : constant Boolean := True;

   --  Here X is resolved to Assertion_Level variable X

   A : Natural := 2 with Ghost => X;

   --  Here False is resolved to Assertion_Level variable False

   B : Natural := 2 with Ghost => True;

   C : Natural := 3 with Ghost => False;

begin
   C := A; -- ERROR: ghost entity cannot appear in this context
   C := B; -- ERROR: ghost entity cannot appear in this context
end Ghost;
