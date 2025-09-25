pragma Assertion_Level (L1, depends => Static);
pragma Assertion_Level (L2);


procedure P with SPARK_Mode is

   type T is new Integer with Iterable =>
     (First       => First,
      Next        => Next,
      Has_Element => Has_Element);

   function First (X : T) return Integer is (Integer (X)) with Ghost => L1;
   function Next (X : T; Y : Integer) return Integer is (Y + 1) with Ghost => L1;
   function Has_Element (X : T; Y : Integer) return Boolean is (Y < 100) with Ghost => L1;

   function F (I : Integer) return Boolean with Ghost => L2;
   function F (I : Integer) return Boolean is (True);

   function G (X : T) return Boolean with
     Import,
     Pre => (L2 => (for all I in X => F (I))); -- ERROR: incompatible ghost policies in effect
begin
   null;
end;
