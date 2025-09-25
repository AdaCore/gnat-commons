package P1.P2 is
   type T0 is new T with private;

private
   type T0 is new T with null record with Destructor => Foo; -- ERROR: aspect Destructor on full view cannot denote public primitive

   overriding
   procedure Foo (X : in out T0);
end P1.P2;
