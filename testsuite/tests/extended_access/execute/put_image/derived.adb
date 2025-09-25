with Report;      use Report;

procedure Derived is
   type My_Array is array (Integer range <>) of Integer;
   type Base_Ext_Acc is access all My_Array with Extended_Access;
   type My_Ext_Acc is new Base_Ext_Acc;

   Some_Array_5 : aliased My_Array := [5, 6, 7];

   Some_Ext_Access     : My_Ext_Acc := Some_Array_5'Access;

   String_Rep : String := Some_Ext_Access'Image;
begin
   Report.Assert (String_Rep (1 .. 17) = "(extended access ");
end Derived;
