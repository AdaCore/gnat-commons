pragma Assertion_Level (Silver);
pragma Assertion_Policy (Silver => Check);
procedure Pre is
   procedure Foo with Pre => (Silver => False); -- THROWS: ADA.ASSERTIONS.ASSERTION_ERROR

   procedure Foo
   is
   begin
      null;
   end Foo;
begin
   Foo;
end Pre;
