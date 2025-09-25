pragma Extensions_Allowed (All_Extensions);
pragma Assertion_Policy (Check);

procedure Main is
   X : Natural := 0;
begin
   for J in 1 .. 2 loop
      X := X + 1;

      if J = 2 then
         goto Continue;
      end if;

      X := X + 1;
      <<Continue>>
      null;
   end loop;

   pragma Assert (X = 3);
end Main;
