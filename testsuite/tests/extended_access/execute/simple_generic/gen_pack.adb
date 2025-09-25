package body Gen_Pack is

   Internal_Array : aliased My_Array (1 .. 100);

   procedure Init_Array (V : T) is
   begin
      Internal_Array := [others => V];
   end Init_Array;

   procedure Set_Elem (I : Integer; V : T) is
   begin
      Internal_Array (I) := V;
   end Set_Elem;

   function Ret_Slice (L, H : Integer) return My_Ext_Acc is
   begin
      return Internal_Array (L .. H)'Access;
   end Ret_Slice;

end Gen_Pack;
