pragma Assertion_Level (L1);
pragma Assertion_Level (L2);
procedure P with SPARK_Mode is
   X : Integer := 1 with Ghost => L1;

   function Foo (X : Integer ) return Boolean is (X = 0)
   with Ghost => L1,
   Pre => (L2 => (declare Val : constant Integer := 0; begin (Val >= X)));

   Res : Boolean with Ghost;

begin
   Res := Foo (1);
end;
