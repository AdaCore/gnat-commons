--  Implicit transitive dependency. Platinum depends on both Silver and Gold
--  levels.
pragma Assertion_Level (Silver);
pragma Assertion_Level (Gold, Depends => [Silver]);
pragma Assertion_Level (Platinum, Depends => [Gold]);
procedure Depends2 is
begin
   null;
end Depends2;
