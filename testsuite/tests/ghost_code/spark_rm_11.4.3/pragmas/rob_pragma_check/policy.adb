pragma Assertion_Level (Silver);
pragma Assertion_Level (Gold, Depends => Silver);
pragma Assertion_Policy (Silver => Check);
procedure Policy is
begin
   pragma Check (Silver, False); --  THROWS: ADA.ASSERTIONS.ASSERTION_ERROR
end Policy;
