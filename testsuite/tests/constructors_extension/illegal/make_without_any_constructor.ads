package Make_Without_Any_Constructor is
   type T is null record;
   O1 : T; -- OK
   O2 : T := T'Make; -- ERROR: No available constructor for "T"
   O3 : T := T'Make (1); -- ERROR: No available constructor for "T"
end Make_Without_Any_Constructor;
