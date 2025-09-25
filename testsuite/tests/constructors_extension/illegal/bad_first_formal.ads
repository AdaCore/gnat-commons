package Bad_First_Formal is
   type W is null record;
   type T is new W;
   procedure -- ERROR: "T'Constructor" must have a first "in" "out" formal of type "T"
     T'Constructor is null;
   procedure T'Constructor
     (Self : Boolean) is null; -- ERROR: "T'Constructor" must have a first "in" "out" formal of type "T"
   procedure T'Constructor (Self : T) is null; -- ERROR: "T'Constructor" must have a first "in" "out" formal of type "T"
   procedure T'Constructor -- ERROR: duplicate body for "T'Constructor" declared at line 8
     (Self : in T) is null; -- ERROR: "T'Constructor" must have a first "in" "out" formal of type "T"
   procedure T'Constructor -- ERROR: duplicate body for "T'Constructor" declared at line 8
     (Self : out T) is null; -- ERROR: "T'Constructor" must have a first "in" "out" formal of type "T"
   procedure T'Constructor (Self : in out W) is null; -- ERROR: "T'Constructor" must have a first "in" "out" formal of type "T"
   procedure W'Constructor (Self : in out T) is null; -- ERROR: "W'Constructor" must have a first "in" "out" formal of type "W"
end Bad_First_Formal;
