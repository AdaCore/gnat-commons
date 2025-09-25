procedure Main2 is
   package B01 is
      --  2024/gnat-607_first_controlling_parameter_01/testb01
      package Testb01 is
         type T1 is tagged private;
         type T2 is tagged private;
      private
         type T1 is tagged null record
           with First_Controlling_Parameter; -- ERROR: GNAT-specific extension

         type T2 is tagged null record;
         pragma First_Controlling_Parameter (T2); -- ERROR: GNAT-specific extension
      end;
   end B01;
begin
   null;
end Main2;
