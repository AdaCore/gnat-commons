pragma Assertion_Level (L1);
pragma Assertion_Level (L2, depends => L1);
pragma Assertion_Level (My_Static, depends => Static);

procedure Ghost_In_Out is
   Arg : Natural := 0;
   Arg_Ghost : Natural := 0 with Ghost;
   Arg_L1 : Natural := 0 with Ghost => L1;
   Arg_L2 : Natural := 0 with Ghost => L2;
   Arg_Static : Natural := 0 with Ghost => Static;
   Arg_My_Static : Natural := 0 with Ghost => My_Static;


   procedure Foo_Ghost (A : in out Natural) with Ghost is
   begin
      A := A + 1;
   end Foo_Ghost;

   procedure Foo_L1 (A : in out Natural) with Ghost => L1 is
   begin
      A := A + 1;
   end Foo_L1;

   procedure Foo_L2 (A : in out Natural) with Ghost => L2 is
   begin
      A := A + 1;
   end Foo_L2;

   procedure Foo_Static (A : in out Natural) with Ghost => Static is
   begin
      A := A + 1;
   end Foo_Static;

   procedure Foo_My_Static (A : in out Natural) with Ghost => My_Static is
   begin
      A := A + 1;
   end Foo_My_Static;

begin
   Foo_Ghost (Arg); -- ERROR: non-ghost variable "Arg" cannot appear as actual in call to ghost procedure
   Foo_L1 (Arg); -- ERROR: non-ghost variable "Arg" cannot appear as actual in call to ghost procedure
   Foo_L2 (Arg); -- ERROR: non-ghost variable "Arg" cannot appear as actual in call to ghost procedure
   Foo_Static (Arg); -- ERROR: non-ghost variable "Arg" cannot appear as actual in call to ghost procedure
   Foo_My_Static (Arg); -- ERROR: non-ghost variable "Arg" cannot appear as actual in call to ghost procedure

   Foo_Ghost (Arg_Ghost);
   Foo_L1 (Arg_Ghost); -- ERROR: incompatible assertion levels in effect
   Foo_L2 (Arg_Ghost); -- ERROR: incompatible assertion levels in effect
   Foo_Static (Arg_Ghost); -- ERROR: incompatible assertion levels in effect
   Foo_My_Static (Arg_Ghost); -- ERROR: incompatible assertion levels in effect

   Foo_Ghost (Arg_L1); -- ERROR: incompatible assertion levels in effect
   Foo_L1 (Arg_L1);
   Foo_L2 (Arg_L1); -- ERROR: incompatible assertion levels in effect
   Foo_Static (Arg_L1); -- ERROR: incompatible assertion levels in effect
   Foo_My_Static (Arg_L1); -- ERROR: incompatible assertion levels in effect

   Foo_Ghost (Arg_L2); -- ERROR: incompatible assertion levels in effect
   Foo_L1 (Arg_L2); -- ERROR: incompatible assertion levels in effect
   Foo_L2 (Arg_L2);
   Foo_Static (Arg_L2); -- ERROR: incompatible assertion levels in effect
   Foo_My_Static (Arg_L2); -- ERROR: incompatible assertion levels in effect

   Foo_Ghost (Arg_Static); -- ERROR: incompatible assertion levels in effect
   Foo_L1 (Arg_Static); -- ERROR: incompatible assertion levels in effect
   Foo_L2 (Arg_Static); -- ERROR: incompatible assertion levels in effect
   Foo_Static (Arg_Static);
   Foo_My_Static (Arg_Static); -- ERROR: incompatible assertion levels in effect

   Foo_Ghost (Arg_My_Static); -- ERROR: incompatible assertion levels in effect
   Foo_L1 (Arg_My_Static); -- ERROR: incompatible assertion levels in effect
   Foo_L2 (Arg_My_Static); -- ERROR: incompatible assertion levels in effect
   Foo_Static (Arg_My_Static); -- ERROR: incompatible assertion levels in effect
   Foo_My_Static (Arg_My_Static);
end Ghost_In_Out;
