pragma Assertion_Level (Silver);
pragma Assertion_Level (Gold, Depends => Silver);
pragma Assertion_Level (Platinum, Depends => Gold);

procedure Main  with spark_mode is

   package P with Ghost => Silver,
     Abstract_State => (State with Ghost => Gold)
   is
      function F return Boolean;
   end P;
   package body P with Refined_State => (State => (X, Y, Z, W)) is -- ERROR: incompatible assertion levels in effect
      X : Integer;
      Y : Integer with Ghost => Gold; --  This is OK
      Z : Integer with Ghost => Platinum; --  This is OK as Platinum depends on Gold
      W : Integer with Ghost;
      function F return Boolean is (True);
   end P;

   package P1 with Ghost => Silver,
     Abstract_State => (State with Ghost)
   is
      function F return Boolean;
   end P1;
   package body P1 with Refined_State => (State => (X, Y, Z, W)) is
      X : Integer;
      Y : Integer with Ghost => Gold;
      Z : Integer with Ghost => Platinum;
      W : Integer with Ghost;
      function F return Boolean is (True);
   end P1;

   package P2 with Ghost => Silver,
     Abstract_State => (State with Ghost => Static)
   is
      function F return Boolean;
   end P2;
   package body P2 with Refined_State => (State => (X, Y, Z, W)) is -- ERROR: incompatible assertion levels in effect
      X : Integer;
      Y : Integer with Ghost => Gold;
      Z : Integer with Ghost => Platinum;
      W : Integer with Ghost;
      function F return Boolean is (True);
   end P2;

   --  Non-Ghost state can have ghost refinements

   package P3 with
     Abstract_State => State
   is
      function F return Boolean;
   end P3;
   package body P3 with Refined_State => (State => (X, Y, Z, W)) is
      X : Integer;
      Y : Integer with Ghost => Gold;
      Z : Integer with Ghost => Platinum;
      W : Integer with Ghost;
      function F return Boolean is (True);
   end P3;

begin
   null;
end Main;
