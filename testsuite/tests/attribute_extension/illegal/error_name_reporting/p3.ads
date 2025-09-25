package P3 is
   type D_T is null record;
   procedure D_T'CONSTRUCTOR (Self : in out D_T; X : Integer; W : Integer) is null;
   procedure D_T'CONSTRUCTOR (Self : in out D_T; X : Integer; W : Character) is null;
   O1 : D_T := D_T'MAKE (1); -- ERROR: missing argument for parameter "W" in call to "d_t'constructor" declared at line 6
end P3;
