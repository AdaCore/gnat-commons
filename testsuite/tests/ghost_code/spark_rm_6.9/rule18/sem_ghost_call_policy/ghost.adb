pragma Assertion_Level (L1);
pragma Assertion_Policy (L1 => Check);
procedure Ghost is
   X_G : Integer := 1 with Ghost;
   X_L1 : Integer := 1 with Ghost => L1;

   procedure Foo_G (X : in out Integer) with Ghost is
   begin
      X := X + 1;
   end Foo_G;

   procedure Foo_L1 (X : in out Integer) with Ghost => L1 is
   begin
      X := X + 1;
   end Foo_L1;

   procedure Bar_G (X : out Integer) with Ghost is
   begin
      X := 1;
   end Bar_G;

   procedure Bar_L1 (X : out Integer) with Ghost => L1 is
   begin
      X := 1;
   end Bar_L1;

   procedure Baz_G (X : Integer) with Ghost is
   begin
      null;
   end Baz_G;

   procedure Baz_L1 (X : Integer) with Ghost => L1 is
   begin
      null;
   end Baz_L1;


begin
   Foo_G (X_G);
   Foo_G (X_L1); -- ERROR: incompatible assertion levels in effect

   Foo_L1 (X_G); -- ERROR: incompatible assertion levels in effect
   Foo_L1 (X_L1);

   Bar_G (X_G);
   Bar_G (X_L1); -- ERROR: incompatible assertion levels in effect

   Bar_L1 (X_G); -- ERROR: incompatible assertion levels in effect
   Bar_L1 (X_L1);

   Baz_G (X_G);
   Baz_G (X_L1);

   Baz_L1 (X_G); -- ERROR: incompatible ghost policies in effect
   Baz_L1 (X_L1);
end Ghost;
