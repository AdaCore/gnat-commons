pragma Assertion_Level (Silver);
pragma Assertion_Policy (Ghost => Ignore);
pragma Assertion_Policy (Silver => Check);
procedure Ghost is
   X1 : Natural with Ghost;

   function Foo return Natural is (1) with Ghost => Silver;
begin
   X1 := Foo;

   declare
      pragma Assertion_Policy (Silver => Ignore);
   begin
      --  Assertion policy of Foo is not determened by the level of Silver
      --  here but by the level of the ghost region that comes from the policy
      --  applied to X1.

      X1 := Foo;
   end;
end Ghost;
