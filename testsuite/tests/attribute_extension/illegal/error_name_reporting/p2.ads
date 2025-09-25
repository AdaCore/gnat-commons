package P2 is
   type T_T_TT_T is null record;
   procedure T_T_TT_T'CONSTRUCTOR (Self : in out T_T_TT_T; X : Integer; W : Integer) is null;
   procedure T_T_TT_T'CONSTRUCTOR (Self : in out T_T_TT_T; X : Integer; W : Character) is null;
   O1 : T_T_TT_T := T_T_TT_T'MAKE (1); -- ERROR: missing argument for parameter "W" in call to "t_t_tt_t'constructor" declared at line 6
end P2;
