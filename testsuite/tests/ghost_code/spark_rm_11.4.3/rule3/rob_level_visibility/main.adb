with Scopes.Child;
with P;
procedure Main is
   pragma Assertion_Policy (All_Types => Check);
   procedure Bar;
   procedure Bar is
   begin
      pragma Assert (All_Types => False);  -- THROWS: ADA.ASSERTIONS.ASSERTION_ERROR
   end Bar;
begin
   Bar;
end Main;
