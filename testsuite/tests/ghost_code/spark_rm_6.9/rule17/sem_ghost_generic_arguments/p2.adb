procedure P2 with SPARK_Mode is
   pragma Assertion_Policy (Check);
   pragma Assertion_Policy (Ghost => Ignore);
   generic
      with function F return Boolean;
   package G with Ghost is
      procedure P with
        Post => F;
      procedure P is null;
   end G;
begin
   null;
end;
