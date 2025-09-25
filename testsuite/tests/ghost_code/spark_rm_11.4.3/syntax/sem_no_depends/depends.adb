pragma Assertion_Level (Silver, Depends => []);
pragma Assertion_Level (Gold, Depends => (1 .. 0 => <>));
pragma Assertion_Level (Platinum);
procedure Depends is
begin
   null;
end Depends;
