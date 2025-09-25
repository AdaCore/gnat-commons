--  Example of a dependency diamond.
pragma Assertion_Level (Silver);
pragma Assertion_Level (Gold1, Depends => [Silver]);
pragma Assertion_Level (Gold2, Depends => [Silver]);
pragma Assertion_Level (Platinum, Depends => [Gold1, Gold2]);
procedure Depends4 is
begin
   null;
end Depends4;
