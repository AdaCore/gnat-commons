pragma Assertion_Level (L1);

procedure Ghost is
   pragma Assertion_Policy (L1 => Check);

   X_L1 : Integer := 1 with Ghost => L1;
   X_G : Integer := 1 with Ghost;

   procedure Incr_Ghost with Ghost is
   begin
      X_L1 := X_L1 + 1; -- ERROR: incompatible ghost policies in effect
   end Incr_Ghost;

   procedure Incr_L1 with Ghost => L1 is
   begin
      X_G := X_G + 1;
   end Incr_L1;

begin
   Incr_L1;
   Incr_Ghost;
end Ghost;
