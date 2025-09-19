package body Ghost_Pack.Child is
   function Is_Equal_Body (L, R : Integer) return Boolean is
   begin
      return L = R;
   end Is_Equal_Body;

   function Is_Equal_Body_Expr (L, R : Integer) return Boolean
   is (L = R);
end Ghost_Pack.Child;
