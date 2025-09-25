pragma Assertion_Level (Silver);
pragma Assertion_Level (Gold);
pragma Assertion_Level (Platinum);
with Gen_Pack;
procedure Ghost is
   package Pack with Ghost => Silver is
      X : Integer := 1 with Ghost => Gold; -- ERROR: incompatible assertion levels in effect

      function Foo return Boolean is (True) with Ghost => Gold; -- ERROR: incompatible assertion levels in effect

      type Ghost_Integer is new Integer with Ghost => Gold; -- ERROR: incompatible assertion levels in effect

      package Inner with Ghost => Gold is -- ERROR: incompatible assertion levels in effect
         Y : Integer := 2;
      end Inner;

      --  We should not check Generics for assertion level compatibility
      package G is new Gen_Pack (Y => 1);

   end Pack;

   function Bar return Boolean with Ghost => Silver is
      Y : Boolean := True with Ghost => Gold; -- ERROR: incompatible assertion levels in effect
   begin
      return True;
   end Bar;
begin
   null;
end Ghost;
