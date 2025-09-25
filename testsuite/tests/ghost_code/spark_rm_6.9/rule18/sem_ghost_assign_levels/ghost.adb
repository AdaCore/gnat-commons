pragma Assertion_Level (L1);
pragma Assertion_Level (L2, depends => L1);
procedure Ghost is
   X_L1 : Integer := 1 with Ghost => L1;
   X_L2 : Integer := 1 with Ghost => L2;
   X_Static : Integer := 1 with Ghost => Static;
   X_Ghost : Integer := 1 with Ghost;

   procedure Incr1 with Ghost is
   begin
      X_L1 := X_L1 + 1;
      X_L2 := X_L2 + 1;
      X_Static := X_Static + 1;
      X_Ghost := X_Ghost + 1;
   end Incr1;

   procedure Incr2 with Ghost => L1 is
   begin
      X_L1 := X_L1 + 1;
      X_L2 := X_L2 + 1;
      X_Static := X_Static + 1;
      X_Ghost := X_Ghost + 1;
   end Incr2;

   procedure Incr3 with Ghost => L2 is
   begin
      X_L1 := X_L1 + 1; -- ERROR: incompatible assertion levels in effect
      X_L2 := X_L2 + 1;
      X_Static := X_Static + 1;
      X_Ghost := X_Ghost + 1;
   end Incr3;

   procedure Incr4 with Ghost => Static is
   begin
      X_L1 := X_L1 + 1; -- ERROR: incompatible assertion levels in effect
      X_L2 := X_L2 + 1; -- ERROR: incompatible assertion levels in effect
      X_Static := X_Static + 1;
      X_Ghost := X_Ghost + 1;
   end Incr4;

begin
   Incr1;
   Incr2;
   Incr3;
   Incr4;
end Ghost;
