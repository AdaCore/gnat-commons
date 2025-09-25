procedure Constructors_002 is
   pragma Assertion_Policy (Check);

   package Component_Types is
      -- no constructor
      type CT1 is tagged record
         V1 : Integer := 123;
         V2 : Integer := 234;
         V3 : Integer := 345;
      end record;

      -- single-parameter constructor
      type CT2 is tagged record
         V1 : Integer := 123;
         V2 : Integer := 234;
         V3 : Integer := 345;
      end record;

      procedure CT2'Constructor (Self : in out CT2);

      -- multi-parameter constructor
      type CT3 is tagged record
         V1 : Integer := 123;
         V2 : Integer := 234;
         V3 : Integer := 345;
      end record;

      procedure CT3'Constructor (Self : in out CT3; Some_Value : Integer);

      -- both single and mult-parameter constructors
      type CT4 is tagged record
         V1 : Integer := 123;
         V2 : Integer := 234;
         V3 : Integer := 345;
      end record;

      procedure CT4'Constructor (Self : in out CT4);
      procedure CT4'Constructor (Self : in out CT4; Some_Value : Integer);
   end Component_Types;

   package body Component_Types is
      procedure CT2'Constructor (Self : in out CT2) is
      begin
         Self.V1 := 456;
      end CT2'Constructor;

      procedure CT3'Constructor (Self : in out CT3; Some_Value : Integer) is
      begin
         Self.V1 := 567;
         Self.V2 := Some_Value;
      end CT3'Constructor;

      procedure CT4'Constructor (Self : in out CT4) is
      begin
         Self.V1 := 456;
      end CT4'Constructor;

      procedure CT4'Constructor (Self : in out CT4; Some_Value : Integer) is
      begin
         Self.V1 := 567;
         Self.V2 := Some_Value;
      end CT4'Constructor;
   end Component_Types;

   use Component_Types;

   package Enclosing_Types is
      -- no constructors
      type ET1 is record
         C1 : CT1;
         C2 : CT2;
         C3 : CT3 := CT3'Make (777);
         C4 : CT4;
      end record;

      -- required as ET1 has components with constructors
      procedure ET1'Constructor (Self : in out ET1) is null;

      -- constructor without Initialize
      type ET2 is record
         C1 : CT1;
         C2 : CT2;
         C3 : CT3 := CT3'Make (888);
         C4 : CT4;
      end record;

      procedure ET2'Constructor (Self : in out ET2);

      -- constructor with Initialize
      type ET3 is record
         C1               : CT1;
         C2               : CT2;
         C3               : CT3;
         C4               : CT4;
         Bad_Default_Init : Boolean := (raise Program_Error);
      end record;

      procedure ET3'Constructor (Self : in out ET3; ET3_Value : Integer);
   end Enclosing_Types;

   package body Enclosing_Types is
      procedure ET2'Constructor (Self : in out ET2) is
      begin
         Self.C1.V1 := 678;
      end ET2'Constructor;

      procedure ET3'Constructor (Self : in out ET3; ET3_Value : Integer)
      with
        Initialize =>
          (C3 => CT3'Make (Some_Value => ET3_Value), Bad_Default_Init => True)
      is
      begin
         Self.C1.V1 := 789;
      end ET3'Constructor;
   end Enclosing_Types;

   use Enclosing_Types;

   Default_C1 : CT1;
   Default_C2 : CT2;
   Default_C3 : constant CT3 := CT3'Make (Some_Value => 999);
   Default_C4 : CT4;

   C1_For_ET2, CT1_For_ET3 : CT1;
   C3_For_ET1              : constant CT3 := CT3'Make (777);
   C3_For_ET2              : constant CT3 := CT3'Make (888);
   C3_For_ET3              : constant CT3 := CT3'Make (999);

   Obj1 : ET1;
   Obj2 : ET2;
   Obj3 : ET3 := ET3'Make (999);
begin
   C1_For_ET2.V1 := 678;
   CT1_For_ET3.V1 := 789;

   -- We don't use aggregates here; that feature is too advanced for this test.
   -- So expected value checks are performed one component at a time.

   pragma Assert (Obj1.C1 = Default_C1);
   pragma Assert (Obj1.C2 = Default_C2);
   pragma Assert (Obj1.C3 = C3_For_ET1);
   pragma Assert (Obj1.C4 = Default_C4);

   pragma Assert (Obj2.C1 = C1_For_ET2);
   pragma Assert (Obj2.C2 = Default_C2);
   pragma Assert (Obj2.C3 = C3_For_ET2);
   pragma Assert (Obj2.C4 = Default_C4);

   pragma Assert (Obj3.C1 = CT1_For_ET3);
   pragma Assert (Obj3.C2 = Default_C2);
   pragma Assert (Obj3.C3 = C3_For_ET3);
   pragma Assert (Obj3.C4 = Default_C4);
   pragma Assert (Obj3.Bad_Default_Init);

end Constructors_002;
