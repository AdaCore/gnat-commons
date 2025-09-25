pragma Assertion_Level (Silver);
pragma Assertion_Level (Gold, Depends => [Silver]);
procedure Depends1 is
begin
   null;
end Depends1;
