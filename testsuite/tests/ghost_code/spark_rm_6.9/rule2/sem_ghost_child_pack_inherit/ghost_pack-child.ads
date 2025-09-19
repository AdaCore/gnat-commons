package Ghost_Pack.Child is
   function Is_Equal (L, R : Integer) return Boolean
   is (L = R);

   function Is_Equal_Body (L, R : Integer) return Boolean;

   function Is_Equal_Body_Expr (L, R : Integer) return Boolean;

   Y : constant Boolean := True;
end Ghost_Pack.Child;
