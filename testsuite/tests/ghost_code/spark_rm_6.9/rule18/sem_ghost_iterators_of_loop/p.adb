pragma Assertion_Policy (Pre => Check, Ghost => Ignore);
procedure P with SPARK_Mode is

   type T is new Integer with Iterable =>
     (First       => First,
      Next        => Next,
      Has_Element => Has_Element,
      Element     => Get_Element);

   function First (X : T) return Integer is (Integer (X)) with Ghost;
   function Next (X : T; Y : Integer) return Integer is (Y + 1) with Ghost;
   function Has_Element (X : T; Y : Integer) return Boolean is (Y < 100) with Ghost;
   function Get_Element (X : T; Y : Integer) return Integer is (Integer (X)) with Ghost;

   function F (I : Integer) return Boolean;
   function F (I : Integer) return Boolean is (True);

   function G (X : T) return Integer;

   function G (X : T) return Integer is
      Res : Integer := 1;
   begin
      for I of X loop -- ERROR: ghost entity cannot appear in this context
         Res := Res + 1;
      end loop;
      return Res;
   end G;

   function G2 (X : T) return Integer with Ghost => Runtime;

   function G2 (X : T) return Integer is
      Res : Integer := 1;
   begin
      for I of X loop -- ERROR: incompatible ghost policies in effect
         Res := Res + 1;
      end loop;
      return Res;
   end G2;
begin
   null;
end;
