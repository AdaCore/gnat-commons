pragma Assertion_Level (L1);
pragma Assertion_Level (L2);
pragma Assertion_Policy (L1 => Check);
pragma Assertion_Policy (L2 => Check);
with Ada.Assertions;
procedure Main is

   package Pack is
      type Priv_Typ is private
      with Type_Invariant => (L1 => Is_Valid1 (Priv_Typ), L2 => Is_Valid2 (Priv_Typ)); -- THROWS: ADA.ASSERTIONS.ASSERTION_ERROR
      function Is_Valid1 (Val : Priv_Typ) return Boolean;
      function Is_Valid2 (Val : Priv_Typ) return Boolean;
   private
      type Priv_Typ is new Natural range 0 .. 10;
      function Is_Valid1 (Val : Priv_Typ) return Boolean is (Val >= 0);
      function Is_Valid2 (Val : Priv_Typ) return Boolean is (Val = -1);
   end Pack;

   V1 : Pack.Priv_Typ;
begin
   null;
end Main;
