package body Gen_Pack is

   Internal_Array : aliased My_Array (Init_L .. Init_H);

   procedure Init_Array (V : Elem_T) is
   begin
      Internal_Array := [others => V];
   end Init_Array;

   procedure Set_Elem (I : Range_T; V : Elem_T) is
   begin
      Internal_Array (I) := V;
   end Set_Elem;

   function Ret_Slice (L, H : Range_T) return My_Ext_Acc is
   begin
      return Internal_Array (L .. H)'Access;
   end Ret_Slice;

end Gen_Pack;
