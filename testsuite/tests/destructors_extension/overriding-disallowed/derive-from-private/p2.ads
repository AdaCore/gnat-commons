with P1;

package P2 is
   type T is new P1.T;

   overriding
   procedure Foo (X : in out T); -- ERROR: cannot override destructor
end P2;
