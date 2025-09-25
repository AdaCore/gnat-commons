package My_Types is
   type Big_Integer is record
      Value : Integer;
   end record;

   function "=" (L, R : Big_Integer) return Boolean
   is (L.Value = R.Value);

   function "<=" (L, R : Big_Integer) return Boolean
   is (L.Value <= R.Value);
end My_Types;
