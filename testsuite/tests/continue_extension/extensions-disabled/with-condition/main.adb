pragma Assertion_Policy (Check);

procedure Main is
   X : Natural := 0;
begin
   for J in 1 .. 2 loop
      X := X + 1;

      continue when J = 2; -- ERROR: continue is a GNAT-specific extension

      X := X + 1;
   end loop;

   pragma Assert (X = 3);
end Main;
