pragma Assertion_Level (Silver);
pragma Assertion_Level (Gold);
pragma Assertion_Level (Platinum);
procedure Ghost is
   --  These are all valid examples of declaration of Ghost entities.
   --
   --  Even though there seems like there is a policy mismatch between the
   --  policy of the level and the parent ghost aspect it is not considered an
   --  error since ghost entity declarations inside an ignored ghost region are
   --  considered to be always ignored, irregardless of the policy applied to
   --  the assertion level (SPARK 6.9 (3)).

   pragma Assertion_Policy (Gold => Check);
   package Pack with Ghost is
      X : Integer := 1 with Ghost => Gold;

      function Foo return Boolean is (True) with Ghost => Gold;

      type Ghost_Integer is new Integer with Ghost => Gold;

      package Sub_Pack with Ghost => Gold is
          X : Integer := 1 with Ghost => Gold;
      end Sub_Pack;

      package Sub_Pack2 is
         X : Integer := 1 with Ghost => Gold;

         function Foo return Boolean is (True) with Ghost => Gold;

         type Ghost_Integer is new Integer with Ghost => Gold;

      end Sub_Pack2;
   end Pack;

   function Bar return Boolean with Ghost is
      Y : Boolean := True with Ghost => Gold;
   begin
      return True;
   end Bar;
begin
   null;
end Ghost;
