pragma Extensions_Allowed (All_Extensions);
pragma Assertion_Policy (Check);

--  In short, this test is there to ensure that expansion of continue
--  statements is not missing a call to Adjust_Condition.

procedure BoolRep is
   type HBool is new Boolean;
   for HBool use (16#5a#, 16#a5#);

   N : Natural := 0;

   X : HBool := False;
begin
   for J in 1 .. 1 loop
      N := N + 1;

      continue when X;

      N := N + 1;
   end loop;

   pragma Assert (N = 2);
end BoolRep;
