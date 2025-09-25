pragma Assertion_Level (L1);
pragma Assertion_Level (L2, Depends => [L1, Static]);
procedure P with SPARK_Mode is
   pragma Assertion_Policy (Check);
   generic
   package G is
      function F return Boolean with
        Ghost => L2,
        Import;
      procedure P with
        Import,
        Post => (L2 => F);
   end G;

   generic
   package G2 with Ghost => L1 is
      package I is new G;
   end G2;

begin
   null;
end;
