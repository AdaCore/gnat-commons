pragma Assertion_Level (L1);
pragma Assertion_Level (L2, Depends => L1);
pragma Assertion_Policy (Ghost => Check);

procedure Ghost is
   package P_L1 with Ghost is
      function Foo return Integer;
      function Foo_L1 return Integer with Ghost => L1;
      function Foo_L2 return Integer with Ghost => L2;
      function Foo_Static return Integer with Ghost => Static;
      function Foo_Ghost return Integer with Ghost;


      function Bar return Integer;
      function Bar_L1 return Integer with Ghost => L1;
      function Bar_L2 return Integer with Ghost => L2;
      function Bar_Static return Integer with Ghost => Static;
      function Bar_Ghost return Integer with Ghost;
   end P_L1;

   package body P_L1 is
      function Foo return Integer
      is (1);

      function Foo_L1 return Integer
      is (1);

      function Foo_L2 return Integer
      is (1);

      function Foo_Static return Integer
      is (1);

      function Foo_Ghost return Integer
      is (1);

      function Bar return Integer
      is
      (Foo
       + Foo_L1
       + Foo_L2
       + Foo_Static -- ERROR: incompatible ghost policies in effect
       + Foo_Ghost);

      function Bar_L1 return Integer
      is
      (Foo
       + Foo_L1
       + Foo_L2
       + Foo_Static -- ERROR: incompatible ghost policies in effect
       + Foo_Ghost);

      function Bar_L2 return Integer
      is
      (Foo
       + Foo_L1
       + Foo_L2
       + Foo_Static -- ERROR: incompatible ghost policies in effect
       + Foo_Ghost);

      function Bar_Static return Integer
      is
      (Foo
       + Foo_L1
       + Foo_L2
       + Foo_Static
       + Foo_Ghost);

      function Bar_Ghost return Integer
      is
      (Foo
       + Foo_L1
       + Foo_L2
       + Foo_Static -- ERROR: incompatible ghost policies in effect
       + Foo_Ghost);

   end P_L1;

begin
   null;
end Ghost;
