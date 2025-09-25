procedure P3 with SPARK_Mode is
   pragma Assertion_Policy (Check);
   generic
      with function Eq (X, Y : Integer) return Boolean;
   package G with Ghost => Static is
      procedure PP (X : in out Integer) with
        Import,
        Post => Eq (X, X'Old);
   end G;

   generic
      with function "=" (X, Y : Integer) return Boolean;
   package G2 with Ghost is
      package I is new G ("=");
   end G2;

begin
   null;
end;
