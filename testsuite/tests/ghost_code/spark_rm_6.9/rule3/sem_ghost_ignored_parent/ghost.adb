procedure Ghost is

   pragma Assertion_Policy (Ghost => False);
   procedure Raise_PE_4 (B : Boolean) is null
   with Ghost => Runtime;

   --  It is ok to have a call to enabled ghost code inside disabled ghost
   --  code since the disabled ghost code is going to be removed.

   procedure Catch_PE_4 (B : Boolean) with Ghost, Post => True is
      X : Boolean := True with Ghost => Runtime;
   begin
      Raise_PE_4 (B);
   end Catch_PE_4;
begin
   Catch_PE_4 (True);
end Ghost4;
