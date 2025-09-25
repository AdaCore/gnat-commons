procedure Missing_Body is
   package P is
      type T is null record;
      procedure T'Constructor (Self : in out T); -- ERROR: missing body for "T'Constructor"
   end P;

   package body P is end P;
begin null;
end Missing_Body;
