pragma Assertion_Level (Silver);
pragma Assertion_Level (Gold, depends => Silver);
pragma Assertion_Policy (Gold => Check);
procedure P with SPARK_Mode is
   package Nested_1 with Initial_Condition =>
      (Silver => X >= 0,
       Gold   => X <= 100)
   is
      X : Integer := -10;
   end Nested_1;
begin
   pragma Assert (Nested_1.X > 0);
end P;
