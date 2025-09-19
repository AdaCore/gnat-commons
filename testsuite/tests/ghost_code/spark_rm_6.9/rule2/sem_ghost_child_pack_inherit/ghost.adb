pragma Assertion_Policy (L1 => Check);
with Ghost_Pack.Child; use Ghost_Pack.Child;
procedure Ghost is
   X : Boolean with Ghost => L2;
begin

   --  Validate the level by causing a violation of Rule 18

   X := Is_Equal (1, 1); -- ERROR: incompatible assertion levels in effect
   X := Is_Equal_Body (1, 1); -- ERROR: incompatible assertion levels in effect
   X := Is_Equal_Body_Expr (1, 1); -- ERROR: incompatible assertion levels in effect
   X := Y; -- ERROR: incompatible assertion levels in effect
end Ghost;
