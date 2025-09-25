procedure P4 with SPARK_Mode is
   pragma Assertion_Policy (Check);
   generic
      with function F return Boolean;
   package G with Ghost => Static is
      procedure P with
        Import,
        Post => F;
   end G;

   generic
      with function F return Boolean;
   package G2 with Ghost is
      package I is new G (F);
   end G2;
begin
   null;
end;
