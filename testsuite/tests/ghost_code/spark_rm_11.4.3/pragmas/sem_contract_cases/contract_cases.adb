pragma Assertion_Level (Silver);
pragma Assertion_Policy (Silver => Check);
pragma Assertion_Level (Gold);
pragma Assertion_Policy (Gold => Check);
procedure Contract_Cases is

   function Foo (X : Integer) return Integer with
   Contract_Cases => (Silver => (True => Foo'Result >= 0));

   function Bar (X : Integer) return Integer with
   Contract_Cases => (Silver => (True => Bar'Result >= 0),
                      Gold => (True => Bar'Result >= X));

   function Foo (X : Integer) return Integer is (X);
   function Bar (X : Integer) return Integer is (X);

   A : Integer;
begin
   A := Foo (2);
   A := Foo (4);
end Contract_Cases;
