--  Variants of 0005-097

procedure Testc08i is

   package Test1 is
      type Iface is interface with First_Controlling_Parameter;
      type Type_Implementing_Iface is new Iface with null record
        with First_Controlling_Parameter;

      type Private_Type1 is private;
      type Private_Type2 is private;
   private
      type Private_Type1 is new Type_Implementing_Iface with null record;
      type Private_Type2 is new Type_Implementing_Iface with null record
        with First_Controlling_Parameter;
   end Test1;

   package Test2 is
      type Iface is synchronized interface with First_Controlling_Parameter;

      type Private_Type1 is limited private;
      type Private_Type2 is limited private;
   private
      task type Private_Type1 is new Iface with
         entry P;
      end;
      task type Private_Type2 with First_Controlling_Parameter is new Iface with
         entry P;
      end;
   end Test2;

   package body Test2 is
      task body Private_Type1 is
      begin
         accept P;
      end;
      task body Private_Type2 is
      begin
         accept P;
      end;
   end;
begin
   null;
end;
