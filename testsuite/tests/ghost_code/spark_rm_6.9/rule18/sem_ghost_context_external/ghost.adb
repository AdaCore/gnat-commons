pragma Assertion_Level (L1);
pragma Assertion_Level (L2);
pragma Assertion_Policy (Ghost => Check);
pragma Assertion_Policy (L1 => Ignore);
pragma Assertion_Policy (L2 => Check);

procedure Ghost is

   Y : Integer := 10 with Ghost => L1;

   function Foo (X : Integer) return Integer
   is (X + 1)
   with Pre => (L2 => X > Y), Ghost => L2; -- ERROR: incompatible ghost policies in effect

begin
   null;
end Ghost;
