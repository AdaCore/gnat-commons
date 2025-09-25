pragma Assertion_Policy (Assert => Ignore);
procedure Level is
begin
   pragma Assert (Runtime => False); --  THROWS: ADA.ASSERTIONS.ASSERTION_ERROR
end Level;
