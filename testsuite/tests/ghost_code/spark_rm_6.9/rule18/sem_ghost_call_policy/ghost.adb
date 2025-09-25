pragma Assertion_Level (L1);
pragma Assertion_Level (L2);
procedure Ghost is
   pragma Assertion_Policy (L2 => Check);
   X1_L2 : Integer := 1 with Ghost => L2;

   procedure Incr_L1 (X : in out Integer) with Ghost => L1 is
   begin
      X := X + 1;
   end Incr_L1;

begin
   Incr_L1 (X1_L2); -- ERROR: incompatible ghost policies in effect
end Ghost;
