package Conflicting_Constructors is
   type T is null record;
   procedure T'Constructor (Self : in out T; X : Integer);
   procedure T'Constructor (Self : in out T; X : Positive); -- ERROR: "T'Constructor" conflicts with declaration at line 3
end Conflicting_Constructors;
