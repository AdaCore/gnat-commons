procedure Ghost is

   procedure Test1 is
      function X return Boolean is (True);
      function X_Ghost return Boolean is (True) with Ghost;
      pragma Inline (X_Ghost, X); -- ERROR: pragma "Inline" cannot mention ghost and non-ghost variables
   begin
      null;
   end;

   procedure Test2 is
      function X return Boolean is (True);
      function X_Ghost return Boolean is (True) with Ghost;
      pragma Inline (X, X_Ghost); -- ERROR: pragma "Inline" cannot mention ghost and non-ghost variables
   begin
      null;
   end;

   procedure Test3 is
      function X_Static return Boolean is (True) with Ghost => Static;
      function X_Runtime return Boolean is (True) with Ghost => Runtime;
      pragma Inline (X_Static, X_Runtime); -- ERROR: pragma "Inline" cannot mention checked ghost and ignored ghost variables
   begin
      null;
   end;

   procedure Test4 is
      function X_Static return Boolean is (True) with Ghost => Static;
      function X_Runtime return Boolean is (True) with Ghost => Runtime;
      pragma Inline (X_Runtime, X_Static); -- ERROR: pragma "Inline" cannot mention checked ghost and ignored ghost variables
   begin
      null;
   end;

begin
   null;
end Ghost;
