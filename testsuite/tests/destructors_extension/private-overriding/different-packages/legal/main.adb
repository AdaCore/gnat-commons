with P1.P2;

procedure Main is
begin
   declare
      X : P1.P2.T0;
   begin
      null;
   end;

   pragma Assert (P1.P2.Counter = 1);
end Main;
