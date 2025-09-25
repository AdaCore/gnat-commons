procedure Main is
   type T is array (1 .. 1) of Boolean;
   O : T := (1 => True);
   B : Boolean :=
     (for all I in O'Range =>
        (case I is
           when 1 => True));
begin
   null;
end Main;
