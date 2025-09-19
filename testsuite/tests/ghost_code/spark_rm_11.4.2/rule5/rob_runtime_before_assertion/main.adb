pragma Assertion_Policy (Assert => Ignore);
procedure Main is
begin

   --  Assertion is always activated with level Runtime even if the assertion
   --  kind is disabled.

   pragma Assert (Runtime => False); --  THROWS: ADA.ASSERTIONS.ASSERTION_ERROR
end Main;
