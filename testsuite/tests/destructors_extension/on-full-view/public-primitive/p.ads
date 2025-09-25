package P is
   Counter : Natural := 0;

   type T is private;

   procedure Foo (X : in out T);

private
   type T is null record with Destructor => Foo; -- ERROR: aspect Destructor on full view cannot denote public primitive
end P;
