procedure P with SPARK_Mode is
   package Nested is
      type T is private with Default_Initial_Condition => (Runtime => Is_Zero (T));  -- THROWS: ADA.ASSERTIONS.ASSERTION_ERROR
      function Is_Zero (X : T) return Boolean;
   private
      type T is record
         F : Integer := 1;
      end record;
      function Is_Zero (X : T) return Boolean is (X.F = 0);
   end Nested;
   X : Nested.T;
begin
   pragma Assert (Nested.Is_Zero (X));
end P;
