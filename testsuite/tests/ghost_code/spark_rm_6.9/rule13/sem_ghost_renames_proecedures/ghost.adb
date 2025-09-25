pragma Assertion_Level (L1);
pragma Assertion_Level (L2);
pragma Assertion_Policy (L1 => Check);
pragma Assertion_Policy (L2 => Ignore);

procedure Ghost is
   X1 : Natural := 0
   with Ghost => L1;
   X2 : Natural := 0
   with Ghost => L2;

   procedure Foo1 is null with Ghost => L1;
   procedure Foo2 is null with Ghost => L2;

   package Pack1 with Ghost => L1 is
      A1 : Natural renames X1;
      A2 : Natural renames X2;

      procedure Bar1 renames Foo1;
      procedure Bar2 renames Foo2;
   end Pack1;

   package Pack2 with Ghost => L2 is
      A1 : Natural renames X1;
      A2 : Natural renames X2;

      procedure Bar1 renames Foo1;
      procedure Bar2 renames Foo2;
   end Pack2;
begin
   null;
end Ghost;
