pragma Assertion_Level (L1);
pragma Assertion_Level (L2);
pragma Assertion_Policy (L1 => Check);
procedure Ghost is

   package Pack with Ghost => L1 is
      Y : constant Boolean := True with Ghost;
   end Pack;

   X : Boolean with Ghost => L2;
begin
   X := Pack.Y;
end Ghost;
