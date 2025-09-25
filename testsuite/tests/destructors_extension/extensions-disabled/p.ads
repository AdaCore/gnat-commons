package P is
   type T is null record with Destructor => Foo; -- ERROR: aspect "Destructor" is a GNAT-specific extension

   procedure Foo (X : in out T);
end P;
