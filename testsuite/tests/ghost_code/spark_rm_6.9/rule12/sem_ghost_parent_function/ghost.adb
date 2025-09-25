pragma Assertion_Level (All_Types);
pragma Assertion_Level (Numeric_Types);

pragma Assertion_Policy (All_Types => Ignore);
pragma Assertion_Policy (Numeric_Types => Check);

pragma Assertion_Policy (Assert => Check);

procedure Ghost is
   function Foo return Boolean with Ghost => Numeric_Types is
      X1 : Boolean := False with Ghost => All_Types; -- ERROR: incompatible assertion levels in effect
   begin
      return X1; -- ERROR: incompatible ghost policies in effect
   end Foo;
begin
   pragma Assert (Foo);
end Ghost;
