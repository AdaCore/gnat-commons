procedure Ghost is

   pragma Assertion_Policy (Ghost => Ignore);
   procedure Bar_Runtime (B : Boolean) is null
   with Ghost => Runtime;

   procedure Bar (B : Boolean) is null;

   --  It is ok to have a call to enabled ghost code inside disabled ghost
   --  code since the disabled ghost code is going to be removed.

   procedure Foo (B : Boolean) with Ghost, Post => True is

      --  It Is ok to declare enabled ghost variables inside functions.

      --  Variables declared inside Ignored specs should be considered Ignored.

      X : Boolean := True with Ghost => Runtime;
   begin
      --  It is ok to have a call to enabled ghost code inside disabled ghost
      --  code since the disabled ghost code is going to be removed.
      Bar_Runtime (B);

      Bar_Runtime (B);

      --  It is no different from calling
      Bar (B);
   end Foo;
begin
   Foo (True);
end Ghost;
