package P is
   type T1 is tagged null record with Destructor => Foo;

   procedure Foo (X : in out T1);

   type T2 is new T1 with null record;

   overriding
   procedure Foo (X : in out T2); -- ERROR: cannot override destructor
end P;
