pragma Assertion_Policy (Assert => Ignore, Ghost => Ignore);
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

   function G2 (X : T) return Integer;

   function G2 (X : T) return Integer is
      Y : Integer := 1 with Ghost;

      iC : integer := First (x) with Ghost;
   begin
      --  Technically this should be ok however we reject all loops with ghost
      --  iterable functions inside non-ghost entities.

      while Has_Element (X, iC) loop -- ERROR: ghost entity cannot appear in this context
         declare
            i : integer := Get_Element (x, iC) with Ghost;
         begin
            y := y + 1;
            iC := Next (X, iC);
         end;
      end loop;

      pragma Assert (Y =  Integer (X));
      return Integer (X);
   end G2;
begin
   null;
end;
