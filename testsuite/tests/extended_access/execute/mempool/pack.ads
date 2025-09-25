with GNAT.Debug_Pools;

package Pack is
   Pool : GNAT.Debug_Pools.Debug_Pool;

   type My_Array is array (Integer range <>) of Integer;

   type My_Access is access all My_Array with Extended_Access;
   for My_Access'Storage_Pool use Pool;

   function Ret_Alloc return My_Access;
end Pack;
