pragma Assertion_Level (L1, depends => Static);
pragma Assertion_Level (L2);
pragma Assertion_Policy (L2 => Check);

procedure P with SPARK_Mode is

   generic
   package Gen is
      type T is new Integer
      with
        Iterable =>
         (First       => First,
          Next        => Next,
          Has_Element => Has_Element);

      function First (X : T) return Integer
      is (Integer (X))
      with Ghost => L1;
      function Next (X : T; Y : Integer) return Integer
      is (Y + 1)
      with Ghost => L1;
      function Has_Element (X : T; Y : Integer) return Boolean
      is (Y < 100)
      with Ghost => L1;
   end Gen;

   package P
     with Ghost => L2
   is
      package I is new Gen;
   end P;
begin
   null;
end;
