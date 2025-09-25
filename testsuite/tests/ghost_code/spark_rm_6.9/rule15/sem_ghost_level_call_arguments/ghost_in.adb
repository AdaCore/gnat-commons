pragma Assertion_Level (L1);
pragma Assertion_Level (L2, depends => L1);
pragma Assertion_Level (My_Static, depends => Static);

procedure Ghost_In is
   Arg : Natural := 0;
   Arg_Ghost : Natural := 0 with Ghost;
   Arg_L1 : Natural := 0 with Ghost => L1;
   Arg_L2 : Natural := 0 with Ghost => L2;
   Arg_Static : Natural := 0 with Ghost => Static;
   Arg_My_Static : Natural := 0 with Ghost => My_Static;


   procedure Foo_Ghost (A : Natural) with Ghost is
   begin
      null;
   end Foo_Ghost;

   procedure Foo_L1 (A : Natural) with Ghost => L1 is
   begin
      null;
   end Foo_L1;

   procedure Foo_L2 (A : Natural) with Ghost => L2 is
   begin
      null;
   end Foo_L2;

   procedure Foo_Static (A : Natural) with Ghost => Static is
   begin
      null;
   end Foo_Static;

   procedure Foo_My_Static (A : Natural) with Ghost => My_Static is
   begin
      null;
   end Foo_My_Static;

begin
   Foo_Ghost (Arg);
   Foo_L1 (Arg);
   Foo_L2 (Arg);
   Foo_Static (Arg);
   Foo_My_Static (Arg);

   Foo_Ghost (Arg_Ghost);
   Foo_L1 (Arg_Ghost);
   Foo_L2 (Arg_Ghost);
   Foo_Static (Arg_Ghost);
   Foo_My_Static (Arg_Ghost);

   Foo_Ghost (Arg_L1);
   Foo_L1 (Arg_L1);
   Foo_L2 (Arg_L1);
   Foo_Static (Arg_L1);
   Foo_My_Static (Arg_L1);

   Foo_Ghost (Arg_L2);
   Foo_L1 (Arg_L2);
   Foo_L2 (Arg_L2);
   Foo_Static (Arg_L2);
   Foo_My_Static (Arg_L2);

   Foo_Ghost (Arg_Static);
   Foo_L1 (Arg_Static);
   Foo_L2 (Arg_Static);
   Foo_Static (Arg_Static);
   Foo_My_Static (Arg_Static);

   Foo_Ghost (Arg_My_Static);
   Foo_L1 (Arg_My_Static);
   Foo_L2 (Arg_My_Static);
   Foo_Static (Arg_My_Static);
   Foo_My_Static (Arg_My_Static);
end Ghost_In;
