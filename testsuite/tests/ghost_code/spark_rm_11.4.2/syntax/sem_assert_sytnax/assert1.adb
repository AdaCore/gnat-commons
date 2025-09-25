pragma Assertion_Level (Silver);
pragma Assertion_Level (Gold);
procedure Assert1 is
begin
   pragma Assert (Silver => False);
   pragma Assert (Silver => (False, "raised_assert"));
   pragma Assert (Silver => (Check => False, Message => "raised_assert"));
   pragma Assert (Silver => (Check => False, Message => "silver_assert"),
                  Gold   => (Check => False, Message => "gold_assert"));

end Assert1;
