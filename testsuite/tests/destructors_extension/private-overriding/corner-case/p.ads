package P is
   Counter : Natural := 0;

   type T1 is null record;

   procedure Foo (X : in out T1);

   type T2 is private;

private
   --  Even though the original Foo primitive for T1 is public, the inherited
   --  Foo for T2 is private and so the aspect specification here is legal.
   type T2 is new T1 with Destructor => Foo;
end P;
