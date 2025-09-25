package P is
   Counter : Natural := 0;

   type T1 is tagged null record;

   type T2 is new T1 with private;

private
   procedure Foo (X : in out T1);

   type T2 is new T1 with null record with Destructor => Foo;

   overriding
   procedure Foo (X : in out T2);
end P;
