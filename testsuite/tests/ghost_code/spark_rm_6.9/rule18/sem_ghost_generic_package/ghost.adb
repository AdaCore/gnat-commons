pragma Assertion_Level (Silver);
pragma Assertion_Policy (Silver => Check);

procedure Ghost is

   generic
      type T is private;
   package My_Pack with Ghost => Silver is
      function Is_Equal (L, R : T) return Boolean
      is (L = R);
   end My_Pack;

   package I1 is new My_Pack (Integer);

   A : Integer := 1;
   B : Integer := 1;

   pragma Assertion_Policy (Silver => Ignore);
   package I2 is new My_Pack (Integer);

begin

   pragma Assert (I1.Is_Equal (A, B));
   pragma Assert (I2.Is_Equal (A, B));

end Ghost;
