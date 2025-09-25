package P is
   type T is null record;

   procedure T'Write
     (Stream : not null access Ada.Streams.Root_Stream_Type'Class;
      Item   : in T);
end P;
