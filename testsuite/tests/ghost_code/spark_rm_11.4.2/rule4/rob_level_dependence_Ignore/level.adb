pragma Assertion_Level (Silver);
pragma Assertion_Level (Gold, Depends => Silver);
pragma Assertion_Policy (Gold => Check);
pragma Assertion_Policy (Silver => Ignore);
procedure Level is
begin
   --  Disabling a level also disables all level that depend on it
   pragma Assert (Gold => False);
end Level;
