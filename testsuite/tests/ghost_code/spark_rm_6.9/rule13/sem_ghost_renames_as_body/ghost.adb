pragma Assertion_Level (L1);
pragma Assertion_Level (L2, Depends => L1);
pragma Assertion_Level (L3);
pragma Assertion_Policy (Assert => Check);
pragma Assertion_Policy (Ghost => Check);

procedure Ghost is

   package Pack1 with Ghost => L1 is
      procedure Foo (X : Natural);
   end Pack1;

    package body Pack1 is
      procedure Bar (X : Natural := 0) is null with Ghost => L2;

      procedure Foo (X : Natural) renames Bar;
   end Pack1;

begin
   null;
end Ghost;
