pragma Assertion_Policy (Check);
procedure Dynamic_Assert is
   S1 : String := "Hello";
   S2 : String := "Goodbye";
begin
   null;
   pragma Assert (S1 (1) = 'x', S1 & S2); --  THROWS: ADA.ASSERTIONS.ASSERTION_ERROR
end;
