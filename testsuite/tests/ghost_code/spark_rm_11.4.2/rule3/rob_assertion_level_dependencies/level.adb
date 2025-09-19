pragma Assertion_Level (Silver);
pragma Assertion_Level (Gold1, Depends => Silver);
pragma Assertion_Level (Gold2, Depends => Silver);
pragma Assertion_Level (Platinum, Depends => (Gold1, Gold2));
with Ada.Assertions; use Ada.Assertions;

procedure Level is
   pragma Assertion_Policy (Platinum => Check);

   procedure Enable_All_Parent_Levels is
      pragma Assertion_Policy (Platinum => Check);
      Except_Raised : Boolean;

      --  Verify policies:
      --  Silver  : Checked
      --  Gold1   : Checked
      --  Gold2   : Checked
      --  Platinum: Checked
   begin
      Except_Raised := False;
      begin
         pragma Assert (Platinum => False);
      exception
         when Ada.Assertions.Assertion_Error => Except_Raised := True;
      end;
      if not Except_Raised then
         raise Program_Error;
      end if;

      Except_Raised := False;
      begin
         pragma Assert (Gold1 => False);
      exception
         when Ada.Assertions.Assertion_Error => Except_Raised := True;
      end;
      if not Except_Raised then
         raise Program_Error;
      end if;

      Except_Raised := False;
      begin
         pragma Assert (Gold2 => False);
      exception
         when Ada.Assertions.Assertion_Error => Except_Raised := True;
      end;
      if not Except_Raised then
         raise Program_Error;
      end if;

      Except_Raised := False;
      begin
         pragma Assert (Silver => False);
      exception
         when Ada.Assertions.Assertion_Error => Except_Raised := True;
      end;
      if not Except_Raised then
         raise Program_Error;
      end if;

   end Enable_All_Parent_Levels;

   procedure Disable_All_Child_Levels is
      pragma Assertion_Policy (Platinum => Check);

      pragma Assertion_Policy (Silver => Ignore);

      --  Verify policies:
      --  Silver  : Ignored
      --  Gold1   : Ignored
      --  Gold2   : Ignored
      --  Platinum: Ignored
   begin
      pragma Assert (Silver => False);
      pragma Assert (Gold1 => False);
      pragma Assert (Gold2 => False);
      pragma Assert (Platinum => False);
   end Disable_All_Child_Levels;

   procedure Disable_Child_Levels_Branch is
      pragma Assertion_Policy (Platinum => Check);

      pragma Assertion_Policy (Gold1 => Ignore);

      Except_Raised : Boolean;

      --  Verify policies:
      --  Silver  : Checked
      --  Gold1   : Checked
      --  Gold2   : Ignored
      --  Platinum: Ignored
   begin
      pragma Assert (Platinum => False);

      pragma Assert (Gold1 => False);

      Except_Raised := False;
      begin
         pragma Assert (Gold2 => False);
      exception
         when Ada.Assertions.Assertion_Error => Except_Raised := True;
      end;
      if not Except_Raised then
         raise Program_Error;
      end if;

      Except_Raised := False;
      begin
         pragma Assert (Silver => False);
      exception
         when Ada.Assertions.Assertion_Error => Except_Raised := True;
      end;
      if not Except_Raised then
         raise Program_Error;
      end if;
   end Disable_Child_Levels_Branch;

   procedure Enable_Parent_Levels_Branch is
      pragma Assertion_Policy (Silver => Ignore);
      pragma Assertion_Policy (Gold2 => Check);

      Except_Raised : Boolean;

      --  Verify policies:
      --  Silver  : Checked
      --  Gold1   : Checked
      --  Gold2   : Ignored
      --  Platinum: Ignored

   begin
      pragma Assert (Platinum => False);

      pragma Assert (Gold1 => False);

      Except_Raised := False;
      begin
         pragma Assert (Gold2 => False);
      exception
         when Ada.Assertions.Assertion_Error => Except_Raised := True;
      end;
      if not Except_Raised then
         raise Program_Error;
      end if;

      Except_Raised := False;
      begin
         pragma Assert (Silver => False);
      exception
         when Ada.Assertions.Assertion_Error => Except_Raised := True;
      end;
      if not Except_Raised then
         raise Program_Error;
      end if;
   end Enable_Parent_Levels_Branch;
begin
   Enable_All_Parent_Levels;

   Disable_All_Child_Levels;

   Disable_Child_Levels_Branch;

   Enable_Parent_Levels_Branch;
end Level;
