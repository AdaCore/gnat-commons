pragma Assertion_Policy (Check);
pragma Extensions_Allowed (All_Extensions);

with Ada.Iterator_Interfaces;

procedure Main is
   package P is
      package P is
         function Has_Element (X : Integer) return Boolean;

         package I is new
           Ada.Iterator_Interfaces
             (Cursor      => Integer,
              Has_Element => Has_Element);

         type It is new I.Forward_Iterator with null record;

         function First (X : It) return Integer;
         function Next (X : It; Position : Integer) return Integer;
      end P;

      type Iterable_Type is tagged null record
      with
        Default_Iterator  => Def_It,
        Iterator_Element  => Integer,
        Constant_Indexing => CI;

      function Def_It (X : Iterable_Type) return P.It;

      function CI (A : Iterable_Type; I : Integer) return Integer;
   end P;

   package body P is
      package body P is
         function Has_Element (X : Integer) return Boolean is
         begin
            return X <= 2;
         end Has_Element;

         function First (X : It) return Integer is
         begin
            return 1;
         end First;

         function Next (X : It; Position : Integer) return Integer is
         begin
            return Position + 1;
         end Next;
      end P;

      function Def_It (X : Iterable_Type) return P.It is
      begin
         return P.It'(others => <>);
      end Def_It;

      function CI (A : Iterable_Type; I : Integer) return Integer is
      begin
         return I;
      end CI;
   end P;

   I : P.Iterable_Type;

   N : Natural := 0;
begin
   for J of I loop
      if J = 2 then
         continue;
      end if;

      N := N + 1;
   end loop;

   pragma Assert (N = 1);
end Main;
