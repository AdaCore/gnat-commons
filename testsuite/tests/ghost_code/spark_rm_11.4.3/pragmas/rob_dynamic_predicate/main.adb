pragma Assertion_Level (L1);
pragma Assertion_Level (L2);
pragma Assertion_Policy (L1 => Check);
pragma Assertion_Policy (L2 => Check);
pragma Assertion_Policy (Predicate => Check);
with Ada.Assertions;
procedure Main is

   package Pack is
      subtype Subtyp is Natural range 0 .. 10
      with Dynamic_Predicate => (L1 => Is_Valid1 (Subtyp), L2 => Is_Valid2 (Subtyp));
      function Is_Valid1 (Val : Natural) return Boolean is (Val = -1);
      function Is_Valid2 (Val : Natural) return Boolean is (Val >= 0);
   end Pack;

   V1 : Pack.Subtyp := 1;
begin
   null;
end Main;
