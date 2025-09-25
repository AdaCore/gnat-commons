pragma Assertion_Level (L1);
pragma Assertion_Level (L2, depends => (L1, Static));
pragma Assertion_Policy (L1 => Check);

procedure Ghost is

   generic
   package G is
      function Foo return Boolean is (True)
      with Ghost => L2;
      pragma Annotate (GNATprove, Inline_For_Proof, Foo);

      function Bar return Boolean is (True)
      with Ghost => L2;
      pragma Annotate (GNATprove, Inline_For_Proof, Entity => Bar);
   end G;

   package P_L1 with Ghost => L1 is
      package I is new G;
   end P_L1;

begin
   null;
end Ghost;
