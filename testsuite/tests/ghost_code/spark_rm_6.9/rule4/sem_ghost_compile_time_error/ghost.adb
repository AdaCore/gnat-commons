procedure Ghost is
   A : Boolean := True with Ghost;
   B : Boolean := False;
begin
   pragma Compile_Time_Error (A and B, "CTE");
end Ghost;
