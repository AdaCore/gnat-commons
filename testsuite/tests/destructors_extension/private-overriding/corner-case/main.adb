with P;

procedure Main is
begin
   declare
      X : P.T2;
   begin
      null;
   end;

   pragma Assert (P.Counter = 1);
end Main;
