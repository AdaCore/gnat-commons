pragma Assertion_Level (L1);
pragma Assertion_Level (Other_Level);

with Ada.Assertions; use Ada.Assertions;

procedure Level is

   procedure Check_Only_L1_Level_Assertions is
      pragma Assertion_Policy (Assert => Ignore);
      pragma Assertion_Policy (L1 => Check);

      Except_Raised : Boolean := False;
   begin
      begin
         pragma Assert (L1 => False);
      exception
         when Ada.Assertions.Assertion_Error => Except_Raised := True;
      end;
      if not Except_Raised then
         raise Program_Error;
      end if;

      pragma Assert (False);
      pragma Assert (Other_Level => False);
   end Check_Only_L1_Level_Assertions;

   procedure Check_All_Assertions_Except_L1 is
      pragma Assertion_Policy (Assert => Check);
      pragma Assertion_Policy (L1 => Ignore);

      Except_Raised : Boolean;
   begin
      pragma Assert (L1 => False);

      Except_Raised := False;
      begin
         pragma Assert (False);
      exception
         when Ada.Assertions.Assertion_Error => Except_Raised := True;
      end;
      if not Except_Raised then
         raise Program_Error;
      end if;

      Except_Raised := False;
      begin
         pragma Assert (Other_Level => False);
      exception
         when Ada.Assertions.Assertion_Error => Except_Raised := True;
      end;
      if not Except_Raised then
         raise Program_Error;
      end if;
   end Check_All_Assertions_Except_L1;
begin
   Check_Only_L1_Level_Assertions;

   Check_All_Assertions_Except_L1;
end Level;
