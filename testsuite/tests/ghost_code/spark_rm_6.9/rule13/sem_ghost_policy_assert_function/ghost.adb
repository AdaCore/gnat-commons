pragma Assertion_Level (All_Types);
pragma Assertion_Policy (All_Types => Ignore);
pragma Assertion_Policy (Assert => Check);

procedure Ghost is
   function Foo return Boolean with Ghost => All_Types is
      X1 : Boolean := False;
   begin
      return X1;
   end Foo;
begin
   pragma Assert (Foo); -- ERROR: incompatible ghost policies in effect
end Ghost;
