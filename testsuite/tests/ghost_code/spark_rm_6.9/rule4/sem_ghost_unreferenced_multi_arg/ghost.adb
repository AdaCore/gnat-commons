procedure Ghost is

   procedure Test1 is
      X : Boolean := True;
      X_Ghost : Boolean := True with Ghost;
      pragma Unreferenced (X_Ghost, X); -- ERROR: pragma "Unreferenced" cannot mention ghost and non-ghost variables
   begin
      null;
   end;

   procedure Test2 is
      X : Boolean := True;
      X_Ghost : Boolean := True with Ghost;
      pragma Unreferenced (X, X_Ghost); -- ERROR: pragma "Unreferenced" cannot mention ghost and non-ghost variables
   begin
      null;
   end;

   procedure Test3 is
      X_Static : Boolean := True with Ghost => Static;
      X_Runtime : Boolean := True with Ghost => Runtime;
      pragma Unreferenced (X_Static, X_Runtime); -- ERROR: pragma "Unreferenced" cannot mention checked ghost and ignored ghost variables
   begin
      null;
   end;

   procedure Test4 is
      X_Static : Boolean := True with Ghost => Static;
      X_Runtime : Boolean := True with Ghost => Runtime;
      pragma Unreferenced (X_Runtime, X_Static); -- ERROR: pragma "Unreferenced" cannot mention checked ghost and ignored ghost variables
   begin
      null;
   end;

begin
   null;
end Ghost;
