with Report;      use Report;

procedure Main1 is
   type My_Array is array (Integer range <>) of Integer;
   type My_Ext_Acc is access all My_Array with Extended_Access;

   Some_Array_5 : aliased My_Array := [5, 6, 7];

   Some_Ext_Access     : My_Ext_Acc := Some_Array_5'Access;

   String_Rep : String := Some_Ext_Access'Image;
begin
   --  1 pointer + 2 integer bounds
   Report.Assert
     (My_Ext_Acc'Object_Size,
      Standard'Address_Size + Integer'Object_Size * 2);

   Report.Assert (String_Rep (1 .. 17) = "(extended access ");
end Main1;
