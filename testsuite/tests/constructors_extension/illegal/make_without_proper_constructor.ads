package Make_Without_Proper_Constructor is
   type T is null record;
   procedure T'Constructor (Self : in out T; X, Y : Integer; Z : Integer := 0) is null;
   procedure T'Constructor (Self : in out T; X : Character; Y : Integer := 0) is null;
   procedure T'Constructor (Self : in out T; X : Integer; Y : Character; Z : Integer) is null;
   procedure T'Constructor (Self : in out T; X : Integer; Y, W : Character) is null;
   O1 : T := T'Make (1, Y => 2); -- OK
   O2 : T := T'Make (1, 'c'); -- ERROR: missing argument for parameter "W" in call to "t'constructor" declared at line 6
end Make_Without_Proper_Constructor;
