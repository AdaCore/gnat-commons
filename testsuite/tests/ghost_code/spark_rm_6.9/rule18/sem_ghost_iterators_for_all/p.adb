pragma Assertion_Policy (Pre => Check, Ghost => Ignore);
procedure P with SPARK_Mode is

   type T is new Integer with Iterable =>
     (First       => First,
      Next        => Next,
      Has_Element => Has_Element);

   function First (X : T) return Integer is (Integer (X)) with Ghost;
   function Next (X : T; Y : Integer) return Integer is (Y + 1) with Ghost;
   function Has_Element (X : T; Y : Integer) return Boolean is (Y < 100) with Ghost;

   function F (I : Integer) return Boolean;
   function F (I : Integer) return Boolean is (True);

   function G (X : T) return Boolean with
     Import,
     Pre => ((for all I in X => F (I))); -- ERROR: incompatible ghost policies in effect
begin
   null;
end;
