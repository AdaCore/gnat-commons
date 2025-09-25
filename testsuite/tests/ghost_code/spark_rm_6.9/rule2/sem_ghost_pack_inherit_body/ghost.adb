pragma Assertion_Level (Silver);
pragma Assertion_Policy (Silver => Check);
procedure Ghost is

   package Pack
     with Ghost => Silver
   is
      function Is_Equal (A, B : Integer) return Boolean;

      function Is_Equal2 (A, B : Integer) return Boolean with Ghost => True;
   end Pack;

   package body Pack
   is
      function Is_Equal (A, B : Integer) return Boolean is
      begin
         return A = B;
      end Is_Equal;

      function Is_Equal2 (A, B : Integer) return Boolean is
      begin
         return A = B;
      end Is_Equal2;
   end Pack;

   A : Integer := 1;
   B : Integer := 1;
begin
   pragma Assert (Pack.Is_Equal (A, B));
end Ghost;
