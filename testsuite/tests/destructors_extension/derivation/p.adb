package body P is
   procedure Drop1 (X : in out T1) is
   begin
      Dropped1 := True;
   end Drop1;

   procedure Drop2 (X : in out T2) is
   begin
      Dropped2 := True;
   end Drop2;
end P;
