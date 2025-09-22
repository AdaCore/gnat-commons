package Pack is
   type Array_Type is array (Integer range <>) of Boolean;

   package Gen_Pack is
      generic
         type T is private;
         type T_Array is array (Integer range <>) of T;
      package Gen_Pack_N is
         type T_Access is access all T_Array with Extended_Access;

         type T_Rec is record
            F : T_Access;
         end record;
      end Gen_Pack_N;
   end Gen_Pack;

   package P is new Gen_Pack.Gen_Pack_N (Boolean, Array_Type);
   subtype P_T_Rec is P.T_Rec;

   M : aliased Pack.Array_Type := (True, False, True, False);
   V : P_T_Rec := (F => M'Access);
end Pack;
