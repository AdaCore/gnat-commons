package Testc11_Pkg is
   type T1 is tagged record
      Data1 : Natural;
   end record with First_Controlling_Parameter;

   type T2 is new T1 with record
      Data2 : Natural;
   end record with First_Controlling_Parameter => False;  -- ERROR: specification.*can only confirm parent value

   type T3 is new T1 with record
      Data2 : Natural;
   end record;
   pragma First_Controlling_Parameter (T3, False);  -- ERROR: specification.*can only confirm parent value
end;
