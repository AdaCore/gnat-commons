package Testc10_Pkg is
   type T1 is tagged record
      Data : Natural := 999;
   end record with First_Controlling_Parameter;

   function Constructor return T1;

   --

   type T2 is tagged record
      Data : Natural := 999;
   end record with First_Controlling_Parameter => True;

   function Constructor return T2;

   --

   type T3 is tagged record
      Data : Natural := 999;
   end record;
   pragma First_Controlling_Parameter (True);  -- ERROR: pragma.*?must specify tagged.*?type

   function Constructor return T3;
end;
