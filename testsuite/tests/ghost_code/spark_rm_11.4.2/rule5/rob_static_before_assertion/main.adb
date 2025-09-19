pragma Assertion_Level (My_Static, Depends => Static);
pragma Assertion_Policy (Assert => Check);
procedure Main is
begin

   --  Assertion is always disable with level Static and levels that depend on
   --  static even if the assertion kind is checked.

   pragma Assert (Static => False);
   pragma Assert (My_Static => False);
end Main;
