pragma Assertion_Level (L);
procedure Ghost is

   generic
      with procedure P with Ghost;
   package G with Ghost => L is
   end G;

   procedure PP is null with Ghost;

   package I is new G (PP);

begin
   null;
end Ghost;
