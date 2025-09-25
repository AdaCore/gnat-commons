pragma Assertion_Level (L1);
generic
   Y : Integer := 1;
package Gen_Pack with Ghost => L1 is

   function Foo (X : Integer) return Integer is (X + Y)
   with Pre => (X > 0), Ghost;
end Gen_Pack;
