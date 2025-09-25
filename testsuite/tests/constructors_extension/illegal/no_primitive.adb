procedure No_Primitive is
   type T is null record;
   procedure T'Constructor (Self : in out T; X, Y : Integer) is null; -- ERROR: "T'Constructor" is required to be a primitive operation
begin
   null;
end No_Primitive;
