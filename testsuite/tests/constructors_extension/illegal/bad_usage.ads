package Bad_Usage is

   type T is tagged null record with Constructor => X; -- WARNING: "Constructor" is not a valid aspect identifier

   X : Integer := T'Constructor; -- ERROR: attribute "Constructor" can only be used to define constructors

   for T'Constructor use T; -- ERROR: attribute "Constructor" cannot be set with definition clause

   function Foo return Boolean is (True);
   procedure Foo'Constructor is null; -- ERROR: prefix "Foo" of attribute "Constructor" must be a type

   type W is null record;
   O : W;
   procedure W'Constructor (Self : in out W) is null; -- ERROR: "W'Constructor" must be defined before freezing at line 13
   function W'Constructor return Boolean is (True); -- ERROR: attribute "Constructor" can only be specified to a procedure
end Bad_Usage;
