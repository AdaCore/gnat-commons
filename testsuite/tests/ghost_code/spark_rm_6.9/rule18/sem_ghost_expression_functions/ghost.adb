pragma Assertion_Level (L1);
pragma Assertion_Level (L2);

pragma Assertion_Policy (L1 => Check);
pragma Assertion_Policy (L2 => Ignore);

procedure Ghost is
   package P2_L1 with Ghost => L1 is
      package G is
         function Foo return Integer with Ghost => Static;

         function Bar return Integer with Ghost => Static;

         function Baz return Integer with Ghost => Static;
      end G;
   end P2_L1;

   package body P2_L1 is
      package body G is
         function Foo return Integer
         is (1);

         function Bar return Integer
         is (Foo + 1);

         function Baz return Integer is
         begin
            return Foo + 1;
         end Baz;
      end G;
   end P2_L1;

begin
   null;
end Ghost;
