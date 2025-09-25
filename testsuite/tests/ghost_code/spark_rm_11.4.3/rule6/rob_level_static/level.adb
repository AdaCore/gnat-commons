pragma Assertion_Policy (Assert => Check);

pragma Assertion_Level (My_Static, Depends => Static);
procedure Level is
begin
   pragma Assert (Static => False);

   pragma Assert (My_Static => False);
end Level;
