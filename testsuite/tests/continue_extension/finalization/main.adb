pragma Extensions_Allowed (All_Extensions);
pragma Assertion_Policy (Check);

with Ada.Finalization;

procedure Main is
   N : Natural := 0;

   type T is new Ada.Finalization.Controlled with null record;

   overriding
   procedure Finalize (X : in out T) is
   begin
      N := N + 1;
   end Finalize;
begin
   for J in 1 .. 2 loop
      declare
         X : T;
      begin
         if J = 2 then
            continue;
         end if;

         N := N + 1;
      end;
   end loop;

   pragma Assert (N = 3);
end Main;
