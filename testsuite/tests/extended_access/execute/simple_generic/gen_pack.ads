generic
type T is private;

package Gen_Pack is
   type My_Array is array (Integer range <>) of T;
   type My_Ext_Acc is access all My_Array with Extended_Access;

   procedure Init_Array (V : T);
   procedure Set_Elem (I : Integer; V : T);

   function Ret_Slice (L, H : Integer) return My_Ext_Acc;
end Gen_Pack;
