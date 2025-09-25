procedure Main is
   type T is array (1 .. 1) of Boolean;
   B : Boolean :=
     (for all I in T'Range =>
        (case I is
           when 1 => True));
begin
   null;
end Main;
