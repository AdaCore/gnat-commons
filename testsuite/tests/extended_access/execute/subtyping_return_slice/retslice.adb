package body Retslice is

   function Leak (L, H : Positive; I : Boolean) return Ext_Access is
      T  : Ext_Access := Lib_Array_1 (L .. H)'Access;
      T2 : Ext_Access := Lib_Array_2 (L .. H)'Access;
   begin
      if I then
         return T;
      else
         return T2;
      end if;
   end Leak;

end Retslice;
