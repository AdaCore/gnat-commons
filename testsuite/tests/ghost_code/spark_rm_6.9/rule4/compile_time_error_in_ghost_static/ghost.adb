pragma Assertion_Policy (Ghost => Ignore);

procedure Ghost is

   procedure Foo (X : in out Integer) with Ghost;

   procedure Foo (X : in out Integer)
   is
      Y : constant Integer := 0;
   begin
      pragma Compile_Time_Error (Y = 0, "Error_Msg"); -- ERROR: Error_Msg
      X := X + 1;
   end Foo;

   Y : Integer := 0 with Ghost;
begin
   Foo (Y);
end Ghost;
