package P1.P2 is
   Counter : Natural := 0;

   type T0 is new T with private;

private
   type T0 is new T with null record with Destructor => Foo;

   overriding
   procedure Foo (X : in out T0);
end P1.P2;
