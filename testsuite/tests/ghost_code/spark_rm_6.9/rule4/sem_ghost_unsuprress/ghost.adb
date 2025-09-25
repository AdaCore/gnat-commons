pragma Check_Name (Test);
procedure Ghost is
   A : Boolean := True with Ghost;
   pragma Unsuppress (Test, A);
begin
   null;
end Ghost;
