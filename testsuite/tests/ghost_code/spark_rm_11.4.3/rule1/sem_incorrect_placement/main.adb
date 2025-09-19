pragma Assertion_Level (OK1);

with Ada.Text_IO;
pragma Assertion_Level (Err1); -- ERROR: incorrect placement for configuration pragma "Assertion_Level"

procedure Main is
   pragma Assertion_Level (Err2); -- ERROR: incorrect placement for configuration pragma "Assertion_Level"
begin
   pragma Assertion_Level (Err3); -- ERROR: incorrect placement for configuration pragma "Assertion_Level"
end Main;
