package Make_With_Wrong_Number_Of_Formals is
   type T is null record;
   procedure T'Constructor (Self : in out T; X : Integer; Y : Integer) is null;
   O1 : T := T'Make (1, 2); -- OK
   O2 : T := T'Make (1); -- ERROR: missing argument for parameter "Y" in call to "t'constructor" declared at line 3
end Make_With_Wrong_Number_Of_Formals;
