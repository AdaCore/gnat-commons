package body P is
   procedure Foo (X : in out T1) is
   begin
      null;
   end Foo;

   procedure Foo (X : in out T2) is
   begin
      Counter := Counter + 1;
   end Foo;
end P;
