pragma Assertion_Level (Silver);
pragma Assertion_Level (Gold, Depends => Silver);
pragma Assertion_Level (Platinum, Depends => Gold);
pragma Assertion_Policy (Silver => Check);
pragma Assertion_Policy (Gold => Check);
pragma Assertion_Policy (Platinum => Check);
procedure Pre is
   procedure Foo (X : Integer)
   with Pre => (Silver   => X > 10,
                Gold     => X > 15, -- THROWS: ADA.ASSERTIONS.ASSERTION_ERROR
                Platinum => X > 20);

   procedure Foo (X : Integer)
   is
   begin
      null;
   end Foo;
begin
   Foo (11);
end Pre;
