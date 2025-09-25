with P1;

package P3 is
   type T is new P1.T with private;

private
   type T is new P1.T with null record with Destructor => Foo; -- ERROR: aspect Destructor on full view cannot denote public primitive

   overriding
   procedure Foo (X : in out T);
end P3;
