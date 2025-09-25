with Ada.Streams; use Ada.Streams;

procedure P is
   type T is tagged null record;
   procedure T'Class'Write
     (Stream : not null access Root_Stream_Type'Class;
      Item   : in T'Class) is null;
begin
   T'Class'Write; -- ERROR:  missing argument for parameter "Stream" in call to "t'class'write" declared at line 5
end P;
