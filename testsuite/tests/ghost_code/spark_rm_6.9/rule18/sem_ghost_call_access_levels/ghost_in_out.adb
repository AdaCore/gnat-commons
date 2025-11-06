pragma Assertion_Level (L1);
pragma Assertion_Level (L2, depends => L1);
pragma Assertion_Level (My_Static, depends => Static);
procedure Ghost_In_Out is
   X_Ghost : Integer := 1 with Ghost;
   X_L1 : Integer := 1 with Ghost => L1;
   X_L2 : Integer := 1 with Ghost => L2;
   X_Static : Integer := 1 with Ghost => Static;
   X_My_Static : Integer := 1 with Ghost => My_Static;

   procedure Foo_Ghost (X : in out Integer) with Ghost is
   begin
      X := X + 1;
   end Foo_Ghost;

   procedure Foo_L1 (X : in out Integer) with Ghost => L1 is
   begin
      X := X + 1;
   end Foo_L1;

   procedure Foo_L2 (X : in out Integer) with Ghost => L2 is
   begin
      X := X + 1;
   end Foo_L2;

   procedure Foo_Static (X : in out Integer) with Ghost => Static is
   begin
      X := X + 1;
   end Foo_Static;

   procedure Foo_My_Static (X : in out Integer) with Ghost => My_Static is
   begin
      X := X + 1;
   end Foo_My_Static;

   A_Foo_Ghost : access procedure (X : in out Integer) := Foo_Ghost'Access with Ghost;
   A_Foo_L1 : access procedure (X : in out Integer) := Foo_L1'Access with Ghost => L1;
   A_Foo_L2 : access procedure (X : in out Integer) := Foo_L2'Access with Ghost => L2;
   A_Foo_Static : access procedure (X : in out Integer) := Foo_Static'Access with Ghost => Static;
   A_Foo_My_Static : access procedure (X : in out Integer) := Foo_My_Static'Access with Ghost => My_Static;

   procedure Region_Ghost with Ghost is
   begin
      A_Foo_Ghost (X_Ghost);
      A_Foo_L1 (X_L1);
      A_Foo_L2 (X_L2);
      A_Foo_Static (X_Static);
      A_Foo_My_Static (X_My_Static);
   end Region_Ghost;

   procedure Region_L1 with Ghost => L1 is
   begin
      A_Foo_Ghost (X_Ghost);
      A_Foo_L1 (X_L1);
      A_Foo_L2 (X_L2);
      A_Foo_Static (X_Static);
      A_Foo_My_Static (X_My_Static);
   end Region_L1;

   procedure Region_L2 with Ghost => L2 is
   begin
      A_Foo_Ghost (X_Ghost);
      A_Foo_L1 (X_L1); -- ERROR: incompatible assertion levels in effect
      A_Foo_L2 (X_L2);
      A_Foo_Static (X_Static);
      A_Foo_My_Static (X_My_Static);
   end Region_L2;

   procedure Region_Static with Ghost => Static is
   begin
      A_Foo_Ghost (X_Ghost);
      A_Foo_L1 (X_L1); -- ERROR: incompatible assertion levels in effect
      A_Foo_L2 (X_L2); -- ERROR: incompatible assertion levels in effect
      A_Foo_Static (X_Static);
      A_Foo_My_Static (X_My_Static);
   end Region_Static;

   procedure Region_My_Static with Ghost => My_Static is
   begin
      A_Foo_Ghost (X_Ghost);
      A_Foo_L1 (X_L1); -- ERROR: incompatible assertion levels in effect
      A_Foo_L2 (X_L2); -- ERROR: incompatible assertion levels in effect
      A_Foo_Static (X_Static);
      A_Foo_My_Static (X_My_Static);
   end Region_My_Static;

begin
   null;
end Ghost_In_Out;
