procedure P with SPARK_Mode is

   generic
      with procedure Lemma is null with Ghost => Static;
   package Gen is
   end Gen;

   package Inst is new Gen;
begin
   null;
end;
