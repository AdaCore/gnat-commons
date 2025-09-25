pragma Assertion_Level (L1);
pragma Assertion_Level (L2);
pragma Assertion_Policy (L1 => Check);
pragma Assertion_Policy (L2 => Check);
with Ada.Assertions;
procedure Main is
   Except_Raised : Boolean;

   package Pack is
      type Tag_Typ is tagged record
         Comp : Natural := 10;
      end record;

      procedure Proc1 (Val : Tag_Typ; Output : out Natural)
      with Post'Class => (L1 => Is_Zero (Output), L2 => Is_Not_Zero (Output));

      procedure Proc2 (Val : Tag_Typ; Output : out Natural)
      with Post'Class => (L1 => Is_Not_Zero (Output), L2 => Is_Zero (Output));

      function Is_Zero (Val : Natural) return Boolean is (Val = 0);
      function Is_Not_Zero (Val : Natural) return Boolean is (Val /= 0);
   end Pack;

   package body Pack is
      procedure Proc1 (Val : Tag_Typ; Output : out Natural) is
      begin
         Output := Val.Comp;
      end Proc1;

      procedure Proc2 (Val : Tag_Typ; Output : out Natural) is
      begin
         Output := Val.Comp;
      end Proc2;
   end Pack;
begin
   Except_Raised := False;
   declare
      V1 : Pack.Tag_Typ;
      Res : Natural;
   begin
      V1.Proc1 (Res);
   exception
      when Ada.Assertions.Assertion_Error => Except_Raised := True;
   end;
   if not Except_Raised then
      raise Program_Error;
   end if;

   Except_Raised := False;
    declare
      V1 : Pack.Tag_Typ;
      Res : Natural;
   begin
      V1.Proc2 (Res);
   exception
      when Ada.Assertions.Assertion_Error => Except_Raised := True;
   end;
   if not Except_Raised then
      raise Program_Error;
   end if;
end Main;
