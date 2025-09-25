pragma Extensions_Allowed (All_Extensions);
pragma Assertion_Policy (Check);

procedure Main is
   NO : Natural := 0;
   NI : Natural := 0;
begin
   Outer :
   for J in 1 .. 2 loop
      Inner :
      for K in 1 .. 2 loop
         if J = 2 and then K = 2 then
            continue Outer;
         end if;

         NI := NI + 1;
      end loop Inner;

      NO := NO + 1;
   end loop Outer;

   pragma Assert (NO = 1);
   pragma Assert (NI = 3);
end Main;
