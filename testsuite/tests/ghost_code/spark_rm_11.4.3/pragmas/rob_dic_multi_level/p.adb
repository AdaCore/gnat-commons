pragma Assertion_Level (Silver);
pragma Assertion_Level (Gold, Depends => Silver);
pragma Assertion_Policy (Gold => Check);

procedure P with SPARK_Mode is

   package Nested is
      --  Both conditions should be checked
      type T1 is private
      with
        Default_Initial_Condition =>
          (Silver => False, -- THROWS: ADA.ASSERTIONS.ASSERTION_ERROR
           Gold   => True);

   private
      type T1 is new Integer;
   end Nested;

   X1 : Nested.T1;
begin
   null;
end;
