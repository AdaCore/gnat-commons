procedure Main3 is
   package B03a is
      pragma Extensions_Allowed (All_Extensions);
      --  2024/gnat-607_first_controlling_parameter_01/testb03a
      generic
         type T is tagged private with First_Controlling_Parameter;
      package GenAspect is
         type V is new T with null record;
      end;

      type T1a is tagged null record;
      package Inst1a is new GenAspect (T1a);  -- ERROR: must be a First_Controlling_Parameter tagged type

      type T2a is tagged null record with First_Controlling_Parameter;
      package Inst2a is new GenAspect (T2a);

      type T3a is new T2a with null record;
      package Inst3a is new GenAspect (T3a);

      --

      generic
         type T is tagged private;
         pragma First_Controlling_Parameter (T);
      package GenPragma is
         type V is new T with null record;
      end;

      type T1b is tagged null record;
      package Inst1b is new GenPragma (T1b);  -- ERROR: must be a First_Controlling_Parameter tagged type

      type T2b is tagged null record;
      pragma First_Controlling_Parameter (T2b);
      package Inst2b is new GenPragma (T2b);

      type T3b is new T2b with null record;
      package Inst3b is new GenPragma (T3b);
   end B03a;
begin
   null;
end Main3;
