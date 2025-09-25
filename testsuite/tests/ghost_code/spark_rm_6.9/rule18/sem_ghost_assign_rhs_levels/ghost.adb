pragma Assertion_Level (L1);
pragma Assertion_Level (L2, depends => L1);
procedure Ghost is
   X_L1     : Integer := 1
   with Ghost => L1;
   X_L2     : Integer := 1
   with Ghost => L2;
   X_Static : Integer := 1
   with Ghost => Static;
   X_Ghost  : Integer := 1
   with Ghost;
begin
   X_L1 := X_L1 + 1;
   X_L1 := X_L2 + 1; -- ERROR: incompatible assertion levels in effect
   X_L1 := X_Static + 1; -- ERROR: incompatible assertion levels in effect
   X_L1 := X_Ghost + 1;

   X_L2 := X_L1 + 1;
   X_L2 := X_L2 + 1;
   X_L2 := X_Static + 1; -- ERROR: incompatible assertion levels in effect
   X_L2 := X_Ghost + 1;

   X_Static := X_L1 + 1;
   X_Static := X_L2 + 1;
   X_Static := X_Static + 1;
   X_Static := X_Ghost + 1;

   X_Ghost := X_L1 + 1;
   X_Ghost := X_L2 + 1;
   X_Ghost := X_Static + 1;
   X_Ghost := X_Ghost + 1;
end Ghost;
