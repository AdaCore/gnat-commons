pragma Ada_2012;
pragma Assertion_Policy (Loop_Invariant => Check);
procedure LoopInvariant is
   X : Integer;
   Y : array (1 .. 10) of Integer;
begin
   X := 1;
   while X <= 10 loop
      Y (X) := 1;
      pragma Loop_Invariant
        (for all J in X'Loop_Entry .. X => Y (J) = 1);
      X := X + 1;
   end loop;
   X := 1;
   while X <= 10 loop
      Y (X) := X;
      pragma Loop_Invariant
        (for all J in X'Loop_Entry .. X => Y (J) = 1); --  THROWS: ADA.ASSERTIONS.ASSERTION_ERROR
      X := X + 1;
   end loop;
end LoopInvariant;
