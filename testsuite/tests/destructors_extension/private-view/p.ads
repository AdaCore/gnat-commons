package P is
   Counter : Natural := 0;

   type T is private with Destructor => Foo;

   procedure Foo (X : in out T);

private
   type T is null record;
end P;
