with P;

procedure Main is
begin
   declare
      X : P.T2;
   begin
      null;
   end;

   pragma Assert (P.Dropped1 and P.Dropped2);
end Main;
