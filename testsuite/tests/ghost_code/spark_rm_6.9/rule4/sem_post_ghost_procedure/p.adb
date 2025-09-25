procedure P with SPARK_Mode is

   pragma Assertion_Policy (Check);
   pragma Assertion_Policy (Ghost => Ignore);

   procedure P (X : in out Integer) with
     Ghost => True,
     Post => X >= X'Old;

   procedure P (X : in out Integer) is null;

   pragma Assertion_Policy (Ghost => Check);

   procedure P2 (X : in out Integer) with
     Ghost => Static,
     Post => X >= X'Old;

   procedure P2 (X : in out Integer) is null;
begin
   null;
end;
