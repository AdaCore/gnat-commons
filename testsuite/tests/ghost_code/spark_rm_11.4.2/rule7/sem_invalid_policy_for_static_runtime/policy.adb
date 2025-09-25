pragma Assertion_Policy (Static => Check); -- ERROR: policy for "Static" cannot be changed to "Check"
pragma Assertion_Policy (Runtime => Ignore); -- ERROR: policy for "Runtime" cannot be changed to "Ignore"

pragma Assertion_Level (My_Static, depends => Static);
pragma Assertion_Level (My_Nested_Static, depends => My_Static);
pragma Assertion_Policy (My_Static => Check); -- ERROR: Policy for a level that depends on "Static" cannot be changed to "Check"
pragma Assertion_Policy (My_Nested_Static => Check); -- ERROR: Policy for a level that depends on "Static" cannot be changed to "Check"

procedure Policy is
begin
   null;
end Policy;
