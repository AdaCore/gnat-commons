with P;

procedure Main is
begin
   declare
      X : P.T;
   begin
      null;
   end;

   pragma Assert (P.Counter = 1);
end Main;
