pragma Assertion_Level (L1);
pragma Assertion_Level (L2);
pragma Assertion_Policy (L1 => Check);
pragma Assertion_Policy (L2 => Check);
with Ada.Assertions;

procedure Main is
   Except_Raised : Boolean;

   package Pack is

      procedure Proc1 (X : in out Natural; Y : in out Natural)
      with
        Subprogram_Variant =>
         (L1 => (Increases => X),
          L2 => (Decreases => Y)
         );

      procedure Proc2 (X : in out Natural; Y : in out Natural)
      with
        Subprogram_Variant => (L1 => (Decreases => X), L2 => (Increases => Y));
   end Pack;

   package body Pack is
      procedure Proc1 (X : in out Natural; Y : in out Natural) is
      begin
         X := X + 1;
         Y := Y + 1;
         if X < 10 then
            Proc1 (X, Y);
         end if;
      end Proc1;

      procedure Proc2 (X : in out Natural; Y : in out Natural) is
      begin
         X := X + 1;
         Y := Y + 1;
         if X < 10 then
            Proc2 (X, Y);
         end if;
      end Proc2;
   end Pack;
begin
   Except_Raised := False;
   declare
      A : Natural := 0;
      B : Natural := 0;
   begin
      Pack.Proc1 (A, B);
   exception
      when Ada.Assertions.Assertion_Error =>
         Except_Raised := True;
   end;
   if not Except_Raised then
      raise Program_Error;
   end if;

   Except_Raised := False;
   declare
      A : Natural := 0;
      B : Natural := 0;
   begin
      Pack.Proc2 (A, B);
   exception
      when Ada.Assertions.Assertion_Error =>
         Except_Raised := True;
   end;
   if not Except_Raised then
      raise Program_Error;
   end if;
end Main;
