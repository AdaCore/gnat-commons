procedure Ghost is
   A : Boolean := True with Ghost;
   pragma Unused (A);
begin
   null;
end Ghost;
