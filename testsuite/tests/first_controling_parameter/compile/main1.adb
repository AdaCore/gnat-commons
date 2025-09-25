procedure Main1 is
   package B00 is
      --  2024/gnat-607_first_controlling_parameter_01/testb00
      pragma Extensions_Allowed (All_Extensions);
      type Rec1 is null record
         with First_Controlling_Parameter; -- ERROR: can only apply to tagged

      type Root1 is tagged null record
         with First_Controlling_Parameter;

      type Child1 is new Root1 with null record
         with First_Controlling_Parameter => False;  -- ERROR: can only confirm parent

      type Rec2 is null record;
      pragma First_Controlling_Parameter (Rec2); -- ERROR: must specify tagged

      type Root2 is tagged null record;
      pragma First_Controlling_Parameter (Root2);

      type Child2 is new Root2 with null record;
      pragma First_Controlling_Parameter (Child2, False); -- ERROR: can only confirm parent
   end B00;
begin
   null;
end Main1;
