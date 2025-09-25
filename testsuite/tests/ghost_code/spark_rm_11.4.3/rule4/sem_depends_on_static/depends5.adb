--  If a pragma depends on Standard.Static then it is never compiled to the
--  runtime.
pragma Assertion_Level (Silver_Static, Depends => [Static]);
procedure Depends5 is
begin
   null;
end Depends5;
