pragma Assertion_Level (Silver);
pragma Assertion_Policy (Assert => Disable);
pragma Assertion_Policy (Silver => Check);
procedure Level is
begin
   pragma Assert (Silver => False); --  THROWS: ADA.ASSERTIONS.ASSERTION_ERROR
end Level;
