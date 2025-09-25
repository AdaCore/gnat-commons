package body P is
   procedure T'Write -- ERROR: GNAT-specific extension
     (Stream : not null access Ada.Streams.Root_Stream_Type'Class; Item : in T)
   is
   begin
      null;
   end T'Write; -- ERROR: GNAT-specific extension
end P;
