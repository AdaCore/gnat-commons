pragma Assertion_Level (Silver);
pragma Assertion_Level (Gold);
pragma Assertion_Policy (Silver => Disable);
pragma Assertion_Policy (Gold => Check);

procedure Assert1 is

begin
   pragma
     Assert (Silver => (Checks => False, Message => "Ignored wrong syntax"));

   pragma
     Assert
       (Silver => (Checks => False, Message => "Wrong syntax"),
        Gold => (Checks => False, Message => "Wrong syntax")); -- ERROR: pragma "Assert" does not allow "Checks" argument
end Assert1;
