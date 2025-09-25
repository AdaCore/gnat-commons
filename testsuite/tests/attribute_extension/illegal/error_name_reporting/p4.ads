package P4 is
   type d_d is null record;
   procedure d_d'CONSTRUCTOR (Self : in out d_d; X : Integer; W : Integer) is null;
   procedure d_d'CONSTRUCTOR (Self : in out d_d; X : Integer; W : Character) is null;
   O1 : d_d := d_d'MAKE (1); -- ERROR: missing argument for parameter "W" in call to "d_d'constructor" declared at line 6
end P4;
