pragma Assertion_Level (Silver);
pragma Assertion_Level (Gold);
pragma Assertion_Level (Platinum);
procedure Ghost is
   pragma Assertion_Policy (Gold => Check);
   package Pack with Ghost is
      X : Integer := 1 with Ghost => Gold; -- ERROR: incompatible ghost policies in effect

      function Foo return Boolean is (True) with Ghost => Gold; -- ERROR: incompatible ghost policies in effect

      type Ghost_Integer is new Integer with Ghost => Gold; -- ERROR: incompatible ghost policies in effect

      package Sub_Pack with Ghost => Gold is -- ERROR: incompatible ghost policies in effect
          X : Integer := 1 with Ghost => Gold;
      end Sub_Pack;

      package Sub_Pack2 is
         X : Integer := 1 with Ghost => Gold; -- ERROR: incompatible ghost policies in effect

         function Foo return Boolean is (True) with Ghost => Gold; -- ERROR: incompatible ghost policies in effect

         type Ghost_Integer is new Integer with Ghost => Gold; -- ERROR: incompatible ghost policies in effect

      end Sub_Pack2;
   end Pack;

   function Bar return Boolean with Ghost is
      Y : Boolean := True with Ghost => Gold; -- ERROR: incompatible ghost policies in effect
   begin
      return True;
   end Bar;
begin
   null;
end Ghost;
