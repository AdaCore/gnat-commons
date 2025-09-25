pragma Assertion_Policy (Check);

procedure Main is
   X : Natural := 0;
begin
   for J in 1 .. 2 loop
      X := X + 1;

      if J = 2 then
         continue; -- ERROR: "continue" is undefined
      end if;

      X := X + 1;
   end loop;

   pragma Assert (X = 3);
end Main;
