pragma Assertion_Level (Silver);
pragma Assertion_Level (Gold1, Depends => Silver);
pragma Assertion_Level (Gold2, Depends => Silver);
pragma Assertion_Level (Platinum, Depends => (Gold1, Gold2));
with Ada.Assertions; use Ada.Assertions;

procedure Level is
   pragma Assertion_Policy (Platinum => Check);
begin

   begin
      pragma Assert (Platinum => False);
   exception
      when Ada.Assertions.Assertion_Error => null;
   end;

   begin
      pragma Assert (Gold1 => False);
   exception
      when Ada.Assertions.Assertion_Error => null;
   end;

   begin
      pragma Assert (Gold2 => False);
   exception
      when Ada.Assertions.Assertion_Error => null;
   end;

   begin
      pragma Assert (Silver => False);
   exception
      when Ada.Assertions.Assertion_Error => null;
   end;

   declare
      pragma Assertion_Policy (Silver => Ignore);
   begin
      pragma Assert (Silver => False);
      pragma Assert (Gold1 => False);
      pragma Assert (Gold2 => False);
      pragma Assert (Platinum => False);
   end;

   declare
      pragma Assertion_Policy (Gold1 => Ignore);
   begin
      pragma Assert (Platinum => False);

      pragma Assert (Gold1 => False);

      begin
         pragma Assert (Gold2 => False);
      exception
         when Ada.Assertions.Assertion_Error => null;
      end;

      begin
         pragma Assert (Silver => False);
      exception
         when Ada.Assertions.Assertion_Error => null;
      end;
   end;
end Level;
