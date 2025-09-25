--  Technically all user defined Assertion_Levels depend on Standard.Runtime.
--  Redefining this dependency should not be considered wrong.
pragma Assertion_Level (Silver, Depends => [Runtime]);
procedure Depends6 is
begin
   null;
end Depends6;
