package Make_Without_Default_Constructor is
   type T is null record;
   procedure T'Constructor (Self : in out T; X, Y : Integer) is null;
   O1 : T; -- ERROR: no default constructor for "T"
   O2 : T := T'Make; -- ERROR: no default constructor for "T"
end Make_Without_Default_Constructor;
