pragma Assertion_Policy (Loop_Invariant => Check, Ghost => Check);
procedure Main with SPARK_Mode is

   type T is new Integer with Iterable =>
     (First       => First,
      Next        => Next,
      Has_Element => Has_Element,
      Element     => Get_Element);

   function First (X : T) return Integer is (Integer (X)) with Ghost => Static;
   function Next (X : T; Y : Integer) return Integer is (Y + 1) with Ghost => Static;
   function Has_Element (X : T; Y : Integer) return Boolean is (Y < 100) with Ghost => Static;
   function Get_Element (X : T; Y : Integer) return Integer is (Integer (X)) with Ghost => Static;

   procedure P (X : T) with Ghost is
   begin
      loop
         pragma Loop_Invariant (Static => (for all I in X => I = 0));
      end loop;
   end P;
begin
   null;
end;
