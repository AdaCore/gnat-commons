pragma Assertion_Level (Silver);
pragma Assertion_Level (Gold, Depends => Silver);
pragma Assertion_Policy (Gold => Check);

procedure P is

   package Nested is

      type T1 is tagged private
      with
        Default_Initial_Condition =>
          (Silver => Is_Valid (T1),
           Gold   => Is_Also_Valid (T1));

      function Is_Valid (X : T1) return Boolean;
      function Is_Also_Valid (X : T1) return Boolean;

      type T2 is new T1 with private
      with
        Default_Initial_Condition =>
          (Silver => Is_Still_Valid (T2),
           Gold   => Is_Still_Also_Valid (T2)); -- THROWS: ADA.ASSERTIONS.ASSERTION_ERROR

      function Is_Still_Valid (X : T2) return Boolean;
      function Is_Still_Also_Valid (X : T2) return Boolean;

   private
      type T1 is tagged record
         A : Integer := 1;
      end record;

      function Is_Valid (X : T1) return Boolean is (X.A >= 0);
      function Is_Also_Valid (X : T1) return Boolean is (X.A > 0);

      type T2 is new T1 with record
         B : Integer := 0;
      end record;

      function Is_Still_Valid (X : T2) return Boolean is (X.B >= 0);
      function Is_Still_Also_Valid (X : T2) return Boolean is (X.B > 0);
   end Nested;

   X1 : Nested.T1;
   X2 : Nested.T2;
begin
   null;
end;
