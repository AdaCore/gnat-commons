with System.Address_To_Access_Conversions;

--  Spans function for symbol values such that an extra indirection is
--  needed to get to the code address for functions (when function symbol
--  values designate function descriptors where the code address is the
--  first component of the descriptor).

separate (System.Object_Reader)
function Spans (Sym : Object_Symbol; Addr : uint64)
   return Boolean
is
   --  Assume we're on a configuration where elf info bits are available

   STT_FUNC : constant := 16#02#;

begin
   if (Sym.Info and STT_FUNC) = 0
      or else Sym.Size = 0
      or else Sym.Value = 0
   then
      return False;
   end if;

   --  Dereference Addr to get the symbol start address.  Beware that,
   --  while the addresses we manipulate here are always uint64 and the
   --  ABIs that get us here are so far 64-bits only, this code will get
   --  compiled for targets where pointers are 32-bits only.

   declare
      package Conv is new
         System.Address_To_Access_Conversions (Object => uint64);

      Sym_Start : constant uint64 :=
         Conv.To_Pointer (System.Address (Sym.Value)).all;
   begin
      return Addr >= Sym_Start and then Addr < Sym_Start + Sym.Size;
   end;
end Spans;
