package body Retslice is

   function Leak (L, H : Positive; I : Boolean) return String_Access is
      T : String_Access := Lib_String (L .. H)'Access;
      T2 : String_Access := Lib_String_2 (L .. H)'Access;
   begin
      if I then
         return T;
      else
         return T2;
      end if;
   end Leak;

end Retslice;
