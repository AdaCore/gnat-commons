pragma Assertion_Level (L1);
pragma Assertion_Level (L2);

procedure Ghost is
   pragma Assertion_Policy (L2 => Check);

   X_L1 : Integer := 1 with Ghost => L2;
   X_L2 : Integer := 1 with Ghost => L2;

   procedure Incr_L1 with Ghost => L1 is
   begin
      X_L2 := X_L2 + 1; -- ERROR: incompatible ghost policies in effect
   end Incr_L1;

   procedure Incr_L2 with Ghost => L2 is
   begin
      X_L1 := X_L1 + 1;
   end Incr_L2;

begin
   Incr_L1;
   Incr_L2;
end Ghost;
