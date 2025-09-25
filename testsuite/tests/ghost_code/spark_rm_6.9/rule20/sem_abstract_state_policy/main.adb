pragma Assertion_Level (Silver);
pragma Assertion_Level (Gold, Depends => Silver);
pragma Assertion_Level (Platinum, Depends => Gold);
pragma Assertion_Policy (Silver => Check);

procedure Main  with Spark_Mode is

   package P1 with Ghost => Silver,
     Abstract_State => (State with Ghost => Silver)
   is
      function F return Boolean;
   end P1;
   package body P1 with Refined_State => (State => (X)) is
      X : Integer with Ghost => Gold;
      function F return Boolean is (True);
   end P1;

   package P2 with Ghost,
     Abstract_State => (State with Ghost)
   is
      function F return Boolean;
   end P2;
   package body P2 with Refined_State => (State => (X)) is -- ERROR: incompatible ghost policies in effect
      X : Integer with Ghost => Silver; -- ERROR: incompatible ghost policies in effect
      function F return Boolean is (True);
   end P2;

begin
   null;
end Main;
