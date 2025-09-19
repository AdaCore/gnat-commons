pragma Assertion_Level (L1);
pragma Assertion_Level (L2);
pragma Assertion_Policy (L1 => Check);

procedure Ghost is

   package Pack with Ghost => L1 is
      function Is_Equal (L, R : Integer) return Boolean is (L = R);

      function Is_Equal_Body (L, R : Integer) return Boolean;

      function Is_Equal_Body_Expr (L, R : Integer) return Boolean;

      Y : constant Boolean := True;
   end Pack;

   package body Pack
   is
      function Is_Equal_Body (L, R : Integer) return Boolean is
      begin
         return L = R;
      end Is_Equal_Body;

      function Is_Equal_Body_Expr (L, R : Integer) return Boolean is (L = R);
   end Pack;

   X : Boolean with Ghost => L2;

   use Pack;
begin

   --  Validate the level by causing a violation of Rule 18

   X := Is_Equal (1, 1); -- ERROR: incompatible assertion levels in effect
   X := Is_Equal_Body (1, 1); -- ERROR: incompatible assertion levels in effect
   X := Is_Equal_Body_Expr (1, 1); -- ERROR: incompatible assertion levels in effect
   X := Y; -- ERROR: incompatible assertion levels in effect
end Ghost;
