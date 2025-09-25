pragma Assertion_Level (L1);
pragma Assertion_Level (L2);
pragma Assertion_Policy (L1 => Check);
pragma Assertion_Policy (L2 => Ignore);
procedure P2 with SPARK_Mode is

   procedure P_L1 with Ghost => L1;
   procedure P_L1 is null;

   procedure P_L2 with Ghost => L2;
   procedure P_L2 is null;

   pragma Assertion_Policy (L1 => Ignore);
   pragma Assertion_Policy (L2 => Check);

begin
   P_L1;
   P_L2; -- ERROR: incompatible ghost policies in effect
end;
