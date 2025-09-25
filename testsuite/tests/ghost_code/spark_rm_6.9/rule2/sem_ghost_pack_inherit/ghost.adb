pragma Assertion_Level (Silver);
pragma Assertion_Level (Gold);
pragma Assertion_Policy (Silver => Check);
procedure Ghost is

   package Pack with Ghost => Silver is
      function Is_Equal (L, R : Integer) return Boolean is (L = R);

      function Is_Equal2 (L, R : Integer) return Boolean is (L = R)
      with Ghost => True;
   end Pack;

   A : Integer := 1;
   B : Integer := 1;
begin
   pragma Assert (Pack.Is_Equal (A, B));
end Ghost;
