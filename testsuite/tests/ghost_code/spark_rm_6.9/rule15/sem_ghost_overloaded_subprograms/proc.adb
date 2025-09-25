procedure Proc is
   procedure Set (X : out Integer) with Ghost;
   procedure Set (X : out Float);

   Dummy_Integer : Integer with Ghost;
   Dummy_Float   : Float;

   procedure Set (X : out Integer) is
   begin
      X := 0;
   end;

   procedure Set (X : out Float) is
   begin
      X := 0.0;
   end;

begin
   Set (Dummy_Integer); --  ghost stuff
   Set (Dummy_Float);   --  non-ghost stuff
end;
