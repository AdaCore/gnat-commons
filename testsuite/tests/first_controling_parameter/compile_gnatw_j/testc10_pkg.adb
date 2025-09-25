package body Testc10_Pkg is
   function Constructor return T1 is
   begin
      return Obj: T1 := T1'(Data => 10);
   end;

   function Constructor return T2 is
   begin
      return Obj: T2 := T2'(Data => 10);
   end;

   function Constructor return T3 is
   begin
      return Obj: T3 := T3'(Data => 10);
   end;

end;
