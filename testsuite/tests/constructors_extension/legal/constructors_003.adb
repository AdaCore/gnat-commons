procedure Constructors_003 is
   pragma Assertion_Policy (Check);

   type Init_Source is (Default_Expr, Init, Assign, Param);
   package Pkg is
      type Rec is record
         S1, S2, S3 : Init_Source := Default_Expr;
         S4         : Init_Source := (raise Program_Error);
      end record;
      procedure Rec'Constructor (Self : in out Rec);
      procedure Rec'Constructor (Self : in out Rec; S4_Source : Init_Source);
   end Pkg;
   use Pkg;

   package body Pkg is
      procedure Rec'Constructor (Self : in out Rec)
      with Initialize => (S2 => Init, S4 => Init)
      is
      begin
         Self.S3 := Assign;
      end Rec'Constructor;

      procedure Rec'Constructor (Self : in out Rec; S4_Source : Init_Source)
      with Initialize => (S3 => Init, S4 => S4_Source)
      is
      begin
         Self.S2 := Assign;
      end Rec'Constructor;
   end Pkg;

   Obj1 : Rec;
   Obj2 : Rec := Rec'Make (S4_Source => Param);
begin
   -- We don't use aggregates here; that feature is too advanced for this test.
   -- So expected value checks are performed one component at a time.

   pragma Assert (Obj1.S1 = Default_Expr);
   pragma Assert (Obj1.S2 = Init);
   pragma Assert (Obj1.S3 = Assign);
   pragma Assert (Obj1.S4 = Init);

   pragma Assert (Obj2.S1 = Default_Expr);
   pragma Assert (Obj2.S2 = Assign);
   pragma Assert (Obj2.S3 = Init);
   pragma Assert (Obj2.S4 = Param);
end Constructors_003;
