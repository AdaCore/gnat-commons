pragma Assertion_Level (L1);
pragma Assertion_Level (L2, depends => L1);
procedure Policy is

   package P_Ghost with Ghost is
      pragma Assertion_Policy (Ghost => Check); -- ERROR: pragma "Assertion_Policy" cannot appear within ghost subprogram or package
      pragma Assertion_Policy (L1 => Check);
      pragma Assertion_Policy (L2 => Check);
   end P_Ghost;

   package P_L1 with Ghost => L1 is
      pragma Assertion_Policy (Ghost => Check); -- ERROR: pragma "Assertion_Policy" cannot appear within ghost subprogram or package
      pragma Assertion_Policy (L1 => Check); -- ERROR: pragma "Assertion_Policy" cannot appear within ghost subprogram or package that depends on "L1"
      pragma Assertion_Policy (L2 => Check);
   end P_L1;

   package P_L2 with Ghost => L2 is
      pragma Assertion_Policy (Ghost => Check); -- ERROR: pragma "Assertion_Policy" cannot appear within ghost subprogram or package
      pragma Assertion_Policy (L1 => Check); -- ERROR: pragma "Assertion_Policy" cannot appear within ghost subprogram or package that depends on "L1"
      pragma Assertion_Policy (L2 => Check); -- ERROR: pragma "Assertion_Policy" cannot appear within ghost subprogram or package that depends on "L2"
   end P_L2;
begin
   null;
end Policy;
