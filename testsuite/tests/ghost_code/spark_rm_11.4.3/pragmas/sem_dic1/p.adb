pragma Assertion_Level (Silver);
pragma Assertion_Level (Gold, Depends => Silver);
pragma Assertion_Policy (Gold => Check);

procedure P with SPARK_Mode is

   package Nested is

      type T is private with Default_Initial_Condition => (Silver => null, Gold => False); -- ERROR: null argument cannot be used together with assertion levels
   private
      type T is new Integer;
   end Nested;

   X1 : Nested.T;
begin
   null;
end;
