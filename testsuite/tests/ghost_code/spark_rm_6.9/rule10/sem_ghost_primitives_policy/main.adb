pragma Assertion_Level (Silver);
pragma Assertion_Level (Gold, Depends => Silver);
pragma Assertion_Policy (Silver => Check);

procedure Main  with Spark_Mode is

   package P1 is
      type T is tagged private with Ghost;
      function F (X : T) return Boolean with Ghost => Silver; -- ERROR: incompatible ghost policies in effect
   private
      type T is tagged record
         B : Boolean := True;
      end record;
   end P1;
   package body P1 is
      function F (X : T) return Boolean is (X.B);
   end P1;

   package P2 is
      type T is tagged private with Ghost => Silver;
      function F (X : T) return Boolean with Ghost => Gold;
   private
      type T is tagged record
         B : Boolean := True;
      end record;
   end P2;
   package body P2 is
      function F (X : T) return Boolean is (X.B);
   end P2;

   package P3 is
      type T is tagged private with Ghost => Silver;
      function F (X : T) return Boolean with Ghost => Silver;
   private
      type T is tagged record
         B : Boolean := True;
      end record;
   end P3;
   package body P3 is
      function F (X : T) return Boolean is (X.B);
   end P3;

   package P4 is
      type T is tagged private with Ghost => Gold;
      function F (X : T) return Boolean with Ghost => Gold;
   private
      type T is tagged record
         B : Boolean := True;
      end record;
   end P4;
   package body P4 is
      function F (X : T) return Boolean is (X.B);
   end P4;

begin
   null;
end Main;
