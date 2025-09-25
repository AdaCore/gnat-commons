pragma Assertion_Level (Silver);
pragma Assertion_Level (Gold, Depends => Silver);
pragma Assertion_Policy (Gold => Check);
procedure Level is
begin
   --  Enabling a level also enables all levels that it depends on
   pragma Assert (Silver => False);  --  THROWS: ADA.ASSERTIONS.ASSERTION_ERROR
end Level;
