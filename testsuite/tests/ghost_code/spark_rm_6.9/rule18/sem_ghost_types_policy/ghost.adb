pragma Assertion_Level (L1);
pragma Assertion_Level (L2);
pragma Assertion_Policy (L1 => Ignore);
pragma Assertion_Policy (L2 => Check);

procedure Ghost is

   type T1 is new Integer with Ghost => L1;
   V1 : T1 := 0 with Ghost => L2; -- ERROR: incompatible ghost policies in effect

   type T2 is new Integer with Ghost => L2;
   V2 : T2 := 0 with Ghost => L1;

begin
   null;
end Ghost;
