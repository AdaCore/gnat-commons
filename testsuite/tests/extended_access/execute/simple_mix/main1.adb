
with Ada.Text_IO; use Ada.Text_IO;
with Report;      use Report;

procedure Main1 is

   type My_Array is array (Integer range <>) of Integer;

   type My_Ext_Acc is access all My_Array with Extended_Access;
   type My_Reg_Acc is access all My_Array;

   Some_Array_3 : aliased My_Array := [1, 2, 3];
   Some_Array_5 : aliased My_Array := [5, 6, 7];

   Some_Regular_Access : My_Reg_Acc := Some_Array_3'Access;
   Some_Ext_Access     : My_Ext_Acc := Some_Array_5'Access;

   procedure Nested is
      subtype My_Sub_Array is My_Array;
      type Other_Reg_Acc is access all My_Sub_Array;
      Some_Sub_Array : aliased My_Sub_Array := [1, 2, 3, 4, 5, 6, 7];
      Some_Sub_Access : Other_Reg_Acc := Some_Sub_Array'Access;
      Idx : Natural := 1;
   begin
      Put_Line ("Nested");
      for E of Some_Sub_Access.all loop
         Put_Line ("- " & E'Image);
         Report.Assert (E, Idx);
         Idx := Idx + 1;
      end loop;
   end Nested;

   procedure Nested_Ext is
      subtype My_Sub_Array is My_Array;
      type Other_Reg_Acc is access all My_Sub_Array with Extended_Access;
      Some_Sub_Array : aliased My_Sub_Array := [1, 2, 3, 4, 5, 6, 7];
      Some_Sub_Access : Other_Reg_Acc := Some_Sub_Array'Access;
      Idx : Natural := 1;
   begin
      Put_Line ("Nested Ext");
      for E of Some_Sub_Access.all loop
         Put_Line ("- " & E'Image);
         Report.Assert (E, Idx);
         Idx := Idx + 1;
      end loop;
   end Nested_Ext;

begin
   Report.Assert
     (My_Ext_Acc'Object_Size,
      Standard'Address_Size + Integer'Object_Size * 2);

   for E of Some_Regular_Access.all loop
      Put_Line ("- " & E'Image);
   end loop;

   for E of Some_Ext_Access.all loop
      Put_Line ("- " & E'Image);
   end loop;

   Some_Regular_Access.all := Some_Ext_Access.all;

   for E of Some_Regular_Access.all loop
      Put_Line ("- " & E'Image);
   end loop;

   for E of Some_Ext_Access.all loop
      Put_Line ("- " & E'Image);
   end loop;

   Report.Assert (Some_Array_3 (Some_Array_3'First), 5);
   Report.Assert (Some_Array_3 (Some_Array_3'First + 1), 6);
   Report.Assert (Some_Array_3 (Some_Array_3'First + 2), 7);


   Nested;
   Nested_Ext;
   Nested;
   Nested_Ext;
end Main1;
