package P is
   Dropped1 : Natural := 0;

   type T1 is null record;

   procedure Drop1 (X : in out T1);

   type T2 is new T1 with Destructor => Drop1;
end P;
