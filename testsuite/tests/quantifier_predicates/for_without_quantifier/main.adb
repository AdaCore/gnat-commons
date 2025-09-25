procedure Main is
   type T is null record
   with
     Dynamic_Predicate =>
       (for I in 1 .. 1 => I = 1); -- ERROR: *
begin
   null;
end Main;
