pragma Assertion_Level (Silver);
pragma Assertion_Level (Gold, Depends => Silver);
pragma Assertion_Level (Platinum, Depends => Gold);
pragma Assertion_Policy (Silver => Check);
pragma Assertion_Policy (Gold => Check);
pragma Assertion_Policy (Platinum => Check);
procedure Pre is
   procedure Foo (X : Integer)
   with Pre => (Silver | Gold => X > 10, -- ERROR: wrong syntax for argument of "Pre"
                Platinum     => X > 20);

   procedure Foo (X : Integer)
   is
   begin
      null;
   end Foo;

   procedure Bar (X : Integer)
   with Pre => (False, -- ERROR: wrong syntax for argument of "Pre"
                Gold     => X > 10,
                Platinum => X > 20);

   procedure Bar (X : Integer)
   is
   begin
      null;
   end Bar;

   procedure Baz (X : Integer)
   with Pre => (Silver => X > 10,
                Gold + Platinum => X > 20); -- ERROR: wrong syntax for argument of "Pre"

   procedure Baz (X : Integer)
   is
   begin
      null;
   end Baz;
begin
   Foo (11);
   Bar (20);
   Baz (20);
end Pre;
