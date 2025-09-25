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
      V1 : Natural := 0 with Ghost => L1;
      V2 : Natural := 0 with Ghost => L2;
   begin
      for Index in 1 .. 3 loop
         pragma Loop_Invariant (L1 => V1 = 0, L2 => V2 = 0);
         V1 := V1 + 1;
      end loop;
   exception
      when Ada.Assertions.Assertion_Error => Except_Raised := True;
   end;
   if not Except_Raised then
      raise Program_Error;
   end if;

   Except_Raised := False;
   declare
      V1 : Natural := 0 with Ghost => L1;
      V2 : Natural := 0 with Ghost => L2;
   begin
      for Index in 1 .. 3 loop
         pragma Loop_Invariant (L1 => V1 = 0, L2 => V2 = 0);
         V2 := V2 + 1;
      end loop;
   exception
      when Ada.Assertions.Assertion_Error => Except_Raised := True;
   end;
   if not Except_Raised then
      raise Program_Error;
   end if;
end Main;
