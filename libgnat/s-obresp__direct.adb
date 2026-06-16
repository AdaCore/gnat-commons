--  Spans function for symbol values directly associated with code
--  addresses for functions.

separate (System.Object_Reader)
function Spans (Sym : Object_Symbol; Addr : uint64) return Boolean is
begin
   return Addr >= Sym.Value and then Addr < Sym.Value + Sym.Size;
end Spans;
