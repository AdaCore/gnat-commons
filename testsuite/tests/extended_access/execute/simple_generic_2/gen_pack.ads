generic
   type Elem_T is private;
   type Range_T is (<>);
   Init_L, Init_H : Range_T;
package Gen_Pack is
   type My_Array is array (Range_T range <>) of Elem_T;
   type My_Ext_Acc is access all My_Array with Extended_Access;

   procedure Init_Array (V : Elem_T);
   procedure Set_Elem (I : Range_T; V : Elem_T);

   function Ret_Slice (L, H : Range_T) return My_Ext_Acc;
end Gen_Pack;
