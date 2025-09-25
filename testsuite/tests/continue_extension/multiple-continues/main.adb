pragma Extensions_Allowed (All_Extensions);
pragma Assertion_Policy (Check);

procedure Main is
   X : Natural := 0;
begin
   for J in 1 .. 3 loop
      X := X + 1;

      if J = 3 then
         continue;
      end if;

      X := X + 1;

      if J = 2 then
         continue;
      end if;

      X := X + 1;
   end loop;

   pragma Assert (X = 6);
end Main;
