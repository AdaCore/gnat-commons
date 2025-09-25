package P1 is
   type TT_T_T_T is null record;
   procedure TT_T_T_T'constructor (Self : in out TT_T_T_T; X : Integer; W : Integer) is null;
   procedure TT_T_T_T'Constructor (Self : in out TT_T_T_T; X : Integer; W : Character) is null;
   O1 : TT_T_T_T := TT_T_T_T'Make (1); -- ERROR: missing argument for parameter "W" in call to "tt_t_t_t'constructor" declared at line 6
end P1;
