package P is
   Counter : Natural := 0;

   type T is private;

private
   type T is null record with Destructor => Foo;

   procedure Foo (X : in out T);
end P;
