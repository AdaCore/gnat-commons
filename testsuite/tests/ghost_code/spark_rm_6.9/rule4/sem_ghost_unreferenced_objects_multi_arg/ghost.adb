procedure Ghost is

   procedure Test1 is
      type X is new Boolean;
      type X_Ghost is new Boolean with Ghost;
      pragma Unreferenced_Objects (X_Ghost, X); -- ERROR: pragma "Unreferenced_Objects" cannot mention ghost and non-ghost variables
   begin
      null;
   end;

   procedure Test2 is
      type X is new Boolean;
      type X_Ghost is new Boolean with Ghost;
      pragma Unreferenced_Objects (X, X_Ghost); -- ERROR: pragma "Unreferenced_Objects" cannot mention ghost and non-ghost variables
   begin
      null;
   end;

   procedure Test3 is
      type X_Static is new Boolean with Ghost => Static;
      type X_Runtime is new Boolean with Ghost => Runtime;
      pragma Unreferenced_Objects (X_Static, X_Runtime); -- ERROR: pragma "Unreferenced_Objects" cannot mention checked ghost and ignored ghost variables
   begin
      null;
   end;

   procedure Test4 is
      type X_Static is new Boolean with Ghost => Static;
      type X_Runtime is new Boolean with Ghost => Runtime;
      pragma Unreferenced_Objects (X_Runtime, X_Static); -- ERROR: pragma "Unreferenced_Objects" cannot mention checked ghost and ignored ghost variables
   begin
      null;
   end;

begin
   null;
end Ghost;
