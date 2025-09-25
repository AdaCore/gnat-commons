procedure P with SPARK_Mode is
   pragma Assertion_Policy (Check);

   procedure P_G1 is null with Ghost;

   procedure P_G2 (X : Boolean) with Ghost => Static is
   begin
      P_G1;
      pragma Assert (X);
   end;

   procedure P_G3 (X : Boolean) with Ghost is
   begin
      P_G2 (True);
      pragma Assert (X);
   end;

   procedure P_G_Assert (X : in out Integer) with
     Ghost => Static;

   procedure P_G_Assert (X : in out Integer) is
   begin
      pragma Assert (X = 0);
   end P_G_Assert;

   procedure P_G_Post (X : in out Integer) with
     Ghost => Static,
     Post => X = X'Old;
   procedure P_G_Post (X : in out Integer) is null;

begin
   null;
end;
