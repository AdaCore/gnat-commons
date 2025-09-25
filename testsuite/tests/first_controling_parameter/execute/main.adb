procedure Main is
   package B00 is
      --  2024/gnat-607_first_controlling_parameter_01/testb00
      pragma Extensions_Allowed (All_Extensions);

      type Root1 is tagged null record
         with First_Controlling_Parameter;

      type Root2 is tagged null record;
      pragma First_Controlling_Parameter (Root2);
   end B00;
begin
   null;
end Main;
