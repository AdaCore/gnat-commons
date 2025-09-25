pragma Assertion_Level (Silver);
pragma Assertion_Level (Gold);
pragma Assertion_Policy (Check);
procedure Pre is
   procedure Foo1 with
   Pre => (Silver => False),
   Pre => (Gold => False) -- ERROR: aspect "Pre" for "Foo1" previously given at line 7
   is
   begin
      null;
   end Foo1;

   procedure Foo2 with
   Pre => (Silver => False),
   Pre => False -- ERROR: aspect "Pre" for "Foo2" previously given at line 13
   is
   begin
      null;
   end Foo2;

   procedure Foo3 with
   Pre => False,
   Pre => (Gold => False) -- ERROR: aspect "Pre" for "Foo3" previously given at line 23
   is
   begin
      null;
   end Foo3;

   procedure Foo4 with
   Pre => (Silver => False, Gold => False),
   Pre => (Silver => False, Gold => False) -- ERROR: aspect "Pre" for "Foo4" previously given at line 31
   is
   begin
      null;
   end Foo4;

begin
   null;
end Pre;
