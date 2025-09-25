pragma Assertion_Level (L1);
pragma Assertion_Level (L2, Depends => [L1, Static]);
pragma Assertion_Policy (Check);

procedure P with SPARK_Mode is

   package P2
     with Ghost => L1
   is
      package P1 is
         function F return Boolean
         with Ghost => L2, Import;
         procedure P
         with Import, Post => (L2 => F);
      end P1;
   end P2;
begin
   null;
end;
