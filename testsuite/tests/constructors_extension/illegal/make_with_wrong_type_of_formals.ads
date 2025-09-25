package Make_With_Wrong_Type_Of_Formals is
   type T is null record;
   procedure T'Constructor (Self : in out T; X : Integer; Y : Integer) is null;
   O1 : T := T'Make (1, 2); -- OK
   O2 : T := T'Make (1, 'c'); -- ERROR: expected type "Standard.Integer"
end Make_With_Wrong_Type_Of_Formals;
