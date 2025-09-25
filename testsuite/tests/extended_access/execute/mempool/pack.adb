package body Pack is
   function Ret_Alloc return My_Access is
   begin
      return new My_Array'(1, 2, 3, 4, 5);
   end Ret_Alloc;
end Pack;
