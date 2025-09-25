pragma Assertion_Level (L1);
pragma Assertion_Level (L2);

pragma Assertion_Policy (L1 => Check);
pragma Assertion_Policy (L2 => Ignore);

procedure Ghost is

   generic
   package G is
      function Foo return Integer with Ghost => Static;

      function Bar return Integer with Ghost => Static;

      function Baz return Integer with Ghost => Static;
   end G;

   package body G is
      function Foo return Integer is (1);

      function Bar return Integer is (Foo + 1);

      function Baz return Integer is
      begin
         return Foo + 1;
      end Baz;
   end G;

   package P_L1 with Ghost => L1 is
      package I is new G;
   end P_L1;

begin
   null;
end Ghost;
