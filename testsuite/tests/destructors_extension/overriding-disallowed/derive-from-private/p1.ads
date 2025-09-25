package P1 is
   type T is private with Destructor => Foo;

   procedure Foo (X : in out T);

private
   type T is null record;

end P1;
