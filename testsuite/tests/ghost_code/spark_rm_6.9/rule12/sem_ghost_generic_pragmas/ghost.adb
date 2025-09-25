pragma Assertion_Policy (Check);
procedure Ghost is

   generic
   package G is
      function Is_Equal (L, R : Integer) return Boolean  is (L = R) with Ghost => Static;

      procedure P;
   end G;

   package body G is
      procedure P is
         procedure Do_Proof with Ghost => Static;

         procedure Do_Proof is
         begin
            for I in 1..2 loop
               pragma Loop_Invariant (if I > 1 then Is_Equal (I, 2));
            end loop;
         end Do_Proof;
      begin
         Do_Proof;
      end P;
   end G;

begin
   null;

end Ghost;
