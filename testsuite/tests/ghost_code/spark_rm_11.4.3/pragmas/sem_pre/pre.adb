pragma Assertion_Level (Silver);
pragma Assertion_Policy (Check);
procedure Pre is
   procedure Foo with Pre => (Silver => False);

   procedure Foo
   is
   begin
      null;
   end Foo;
begin
   Foo;
end Pre;
