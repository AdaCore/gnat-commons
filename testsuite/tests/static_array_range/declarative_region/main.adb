procedure Main is
   type T is array (Positive range <>) of Boolean;
   subtype S is T (1 .. 12)
   with
     Dynamic_Predicate =>
       (for all I in S'Range =>
          (case I is
             when 1 .. 6 => True,
             when 7 .. 12 => False));
begin
   null;
end Main;
