pragma Extensions_Allowed (All_Extensions);

procedure Main is
begin
   for J in 1 .. 1 loop
      begin
         null;
      finally
         continue; -- ERROR: cannot continue out of finally part
      end;
   end loop;
end Main;
