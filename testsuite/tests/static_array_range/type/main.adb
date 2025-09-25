procedure Main is
   type T is array (Positive range <>) of Boolean;
   subtype S is T (1 .. 1);
   B : Boolean :=
     (for all I in S'Range =>
        (case I is
           when 1 => True));
begin
   null;
end Main;
