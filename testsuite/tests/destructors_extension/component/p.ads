package P is
   Counter : Natural := 0;

   type T1 is null record with Destructor => Foo;

   procedure Foo (X : in out T1);

   type T2 is record
      C1 : Boolean;
      C2 : Integer;
      C3 : T1;
   end record;
end P;
