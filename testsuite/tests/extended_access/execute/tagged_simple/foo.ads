package Foo is
   type Private_Type is private;

   function Create_Priv return Private_Type;
   procedure Check (P : Private_Type);
private
   type Integer_Array is array (Positive range <>) of Integer;
   type Acc is access all Integer_Array with Extended_Access;
   type Private_Type is tagged record
      Toto : Acc;
   end record;
end Foo;
