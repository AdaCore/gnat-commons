pragma Assertion_Level (Silver);
pragma Assertion_Policy (Silver => Ignore);
pragma Assertion_Level (Gold);
pragma Assertion_Policy (Gold => Check);
procedure Contract_Cases is

   function Foo (X : Integer) return Integer with
   Contract_Cases => (Silver => (True => Foo'Result >= 0),
                      Gold => (True => Foo'Result >= 0)); -- THROWS: ADA.ASSERTIONS.ASSERTION_ERROR

   function Foo (X : Integer) return Integer is (X);

   A : Integer;
begin
   A := Foo (-1);
end Contract_Cases;
