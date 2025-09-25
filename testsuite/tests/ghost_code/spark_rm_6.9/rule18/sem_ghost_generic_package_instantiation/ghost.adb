pragma Assertion_Level (L1);
pragma Assertion_Level (L2);

pragma Assertion_Policy (L1 => Check);
pragma Assertion_Policy (L2 => Ignore);

procedure Ghost is

   generic
   package G_L1 with Ghost => L1 is
   end G_L1;

   generic
   package G_L2 with Ghost => L2 is
   end G_L2;

   package P_L1 with Ghost => L1 is
      package I is new G_L2;
   end P_L1;

   package P_L2 with Ghost => L2 is
      package I is new G_L1; -- ERROR: incompatible ghost policies in effect
   end P_L2;

begin
   null;
end Ghost;
