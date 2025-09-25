pragma Assertion_Level (L1);
pragma Assertion_Level (L2);
pragma Assertion_Policy (L1 => Check);
pragma Assertion_Policy (L2 => Check);
with Ada.Assertions;
procedure Main is
   Except_Raised : Boolean;
begin
   Except_Raised := False;
   declare
      V1 : Natural := 1 with Ghost => L1;
      V2 : Natural := 0 with Ghost => L2;
   begin
      pragma Assert_And_Cut (L1 => V1 = 0, L2 => V2 = 0);
   exception
      when Ada.Assertions.Assertion_Error => Except_Raised := True;
   end;
   if not Except_Raised then
      raise Program_Error;
   end if;

   Except_Raised := False;
   declare
      V1 : Natural := 0 with Ghost => L1;
      V2 : Natural := 1 with Ghost => L2;
   begin
      pragma Assert_And_Cut (L1 => V1 = 0, L2 => V2 = 0);
   exception
      when Ada.Assertions.Assertion_Error => Except_Raised := True;
   end;
   if not Except_Raised then
      raise Program_Error;
   end if;
end Main;
