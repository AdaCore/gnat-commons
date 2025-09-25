pragma Assertion_Level (Silver);
pragma Assertion_Policy (Silver => Check);
procedure Pre is
   procedure Foo (X : Integer);
   pragma Pre (Silver => X > 10); -- THROWS: ADA.ASSERTIONS.ASSERTION_ERROR

   procedure Foo (X : Integer)
   is
   begin
      null;
   end Foo;
begin
   Foo (9);
end Pre;
