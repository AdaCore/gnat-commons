package body P is
   procedure Drop1 (X : in out T1) is
   begin
      Dropped1 := Dropped1 + 1;
   end Drop1;
end P;
