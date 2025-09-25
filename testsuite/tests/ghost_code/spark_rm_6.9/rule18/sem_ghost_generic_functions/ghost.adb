pragma Assertion_Level (Silver);
pragma Assertion_Policy (Silver => Check);
procedure Ghost is

   generic
      type T is private ;
   function Is_Eq_Generic (L, R : T) return Boolean
   with Ghost => Silver;

   function Is_Eq_Generic (L, R : T) return Boolean
   is (L = R);

   A : Integer := 1;
   B : Integer := 1;

   function Is_Equal is new Is_Eq_Generic (Integer);

   pragma Assertion_Policy (Ghost => Check);
   function Is_Equal2 is new Is_Eq_Generic (Integer);
begin

   pragma Assert (Is_Equal (A, B));
end Ghost;
