package P is
   type T1 is tagged null record;

   procedure Foo (X : in out T1);

   type T2 is new T1 with private;

private
   type T2 is new T1 with null record with Destructor => Foo; -- ERROR: aspect Destructor on full view cannot denote public primitive
end P;
