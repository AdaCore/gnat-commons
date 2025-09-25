pragma Assertion_Level (Silver);
pragma Check_Policy (Silver => Check);

procedure Main is
begin
   pragma Assert (Silver => False);  --  THROWS: ADA.ASSERTIONS.ASSERTION_ERROR
end Main;
