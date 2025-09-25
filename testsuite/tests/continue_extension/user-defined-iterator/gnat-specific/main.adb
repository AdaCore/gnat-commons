pragma Assertion_Policy (Check);
pragma Extensions_Allowed (All_Extensions);

with Ada.Iterator_Interfaces;

procedure Main is
   package P is
      type I is null record
      with
        Iterable =>
          (First       => First_Cursor,
           Next        => Advance,
           Has_Element => Cursor_Has_Element,
           Element     => Get_Element);

      function First_Cursor (A : I) return Integer;

      function Advance (A : I; Position : Integer) return Integer;

      function Cursor_Has_Element (A : I; Position : Integer) return Boolean;

      function Get_Element (A : I; Position : Integer) return Integer;
   end P;

   package body P is
      function First_Cursor (A : I) return Integer is
      begin
         return 1;
      end First_Cursor;

      function Advance (A : I; Position : Integer) return Integer is
      begin
         return Position + 1;
      end Advance;

      function Cursor_Has_Element (A : I; Position : Integer) return Boolean is
      begin
         return Position <= 2;
      end Cursor_Has_Element;

      function Get_Element (A : I; Position : Integer) return Integer is
      begin
         return Position;
      end Get_Element;
   end P;

   I : P.I;
begin
   declare
      N : Natural := 0;
   begin
      for J in I loop
         if J = 2 then
            continue;
         end if;

         N := N + 1;
      end loop;

      pragma Assert (N = 1);
   end;

   declare
      N : Natural := 0;
   begin
      for J of I loop
         if J = 2 then
            continue;
         end if;

         N := N + 1;
      end loop;

      pragma Assert (N = 1);
   end;
end Main;
