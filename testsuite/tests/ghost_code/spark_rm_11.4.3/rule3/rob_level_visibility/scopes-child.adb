with P;
package body Scopes.Child is
   pragma Assertion_Policy (All_Types => Check);
   procedure Bar is
   begin
      pragma Assert (All_Types => False);  -- THROWS: ADA.ASSERTIONS.ASSERTION_ERROR
   end Bar;
end Scopes.Child;
