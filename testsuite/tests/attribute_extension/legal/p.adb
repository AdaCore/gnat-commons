package body P is
   procedure T'Write
     (Stream : not null access Ada.Streams.Root_Stream_Type'Class; Item : in T)
   is
   begin
      null;
   end T'Write;

   function T'Overlaps_Storage (Arg : T) return Boolean is
   begin
      return True;
   end T'Overlaps_Storage;
end P;
