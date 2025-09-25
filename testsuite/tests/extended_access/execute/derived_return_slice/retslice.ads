package Retslice is
   type My_Array is
     array (Integer range <>) of Integer;

   type Base_Access is access all My_Array with Extended_Access;

   type Ext_Access is new Base_Access;

   Lib_Array_1 : aliased My_Array :=
     [1  => 1,
      2  => 2,
      3  => 3,
      4  => 4,
      5  => 5,
      6  => 6,
      7  => 7,
      8  => 8,
      9  => 9,
      10 => 10];

   Lib_Array_2 : aliased My_Array :=
     [1  => 7,
      2  => 8,
      3  => 9,
      4  => 10,
      5  => 11,
      6  => 12,
      7  => 12,
      8  => 13,
      9  => 14,
      10 => 15];

   function Leak (L,H : Positive; I: Boolean) return Ext_Access;
end Retslice;
