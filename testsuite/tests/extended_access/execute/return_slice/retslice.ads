package Retslice is
   type String_Access is access all String with Extended_Access;

   Lib_String   : aliased String := "This is a string a lib level";
   Lib_String_2 : aliased String := "bépoauievlyx.rstuierstbéporéptortuiretuire";

   function Leak (L,H : Positive; I: Boolean) return String_Access;
end Retslice;
