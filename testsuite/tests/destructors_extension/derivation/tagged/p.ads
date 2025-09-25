package P is
   Dropped1 : Boolean := False;
   Dropped2 : Boolean := False;

   type T1 is tagged null record with Destructor => Drop1;

   procedure Drop1 (X : in out T1);

   type T2 is new T1 with null record with Destructor => Drop2;

   procedure Drop2 (X : in out T2);
end P;
