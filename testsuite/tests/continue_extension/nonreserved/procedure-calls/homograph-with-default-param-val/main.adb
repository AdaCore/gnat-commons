pragma Extensions_Allowed (All_Extensions);
pragma Assertion_Policy (Check);

procedure Main is
   procedure Continue (X : Integer := 123)
   with Import;

   X : Natural := 0;
begin
   for J in 1 .. 2 loop
      X := X + 1;

      if J = 2 then
         continue; -- ERROR: ambiguity between continue statement and call
      end if;

      X := X + 1;
   end loop;

   pragma Assert (X = 3);
end Main;
