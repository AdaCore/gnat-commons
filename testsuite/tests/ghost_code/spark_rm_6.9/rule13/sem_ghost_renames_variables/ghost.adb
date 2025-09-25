pragma Assertion_Level (L1);
pragma Assertion_Level (L2, Depends => L1);
pragma Assertion_Level (L3);
pragma Assertion_Policy (Assert => Check);
pragma Assertion_Policy (Ghost => Check);

procedure Ghost is
   X1 : Natural := 0
   with Ghost => L1;
   X2 : Natural := 0
   with Ghost => L2;
   X3 : Natural := 0
   with Ghost => L3;
   X4 : Natural := 0
   with Ghost;
   X5 : Natural := 0;

   A1 : Natural renames X1;
   A2 : Natural renames X2;
   A3 : Natural renames X3;
   A4 : Natural renames X4;
   A5 : Natural renames X5;

   package Pack1 with Ghost => L1 is
      A1 : Natural renames X1;
      A2 : Natural renames X2;
      A3 : Natural renames X3;
      A4 : Natural renames X4;
      A5 : Natural renames X5;
   end Pack1;

   package Pack2 with Ghost => L2 is
      A1 : Natural renames X1;
      A2 : Natural renames X2;
      A3 : Natural renames X3;
      A4 : Natural renames X4;
      A5 : Natural renames X5;
   end Pack2;

   package Pack3 with Ghost => L3 is
      A1 : Natural renames X1;
      A2 : Natural renames X2;
      A3 : Natural renames X3;
      A4 : Natural renames X4;
      A5 : Natural renames X5;
   end Pack3;

   package Pack4 with Ghost is
      A1 : Natural renames X1;
      A2 : Natural renames X2;
      A3 : Natural renames X3;
      A4 : Natural renames X4;
      A5 : Natural renames X5;
   end Pack4;

begin
   null;
end Ghost;
