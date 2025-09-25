procedure P with SPARK_Mode is
   pragma Assertion_Policy (Check);
   generic
      with procedure P with Ghost => Static;
   package G with Ghost => Static is
   end G;

   generic
      with procedure P with Ghost => Static;
   package G2 with Ghost is
      package I is new G (P);
   end G2;
begin
   null;
end;
