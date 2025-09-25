procedure Constructors_001 is
   pragma Assertion_Policy (Check);

   package P is
      type T1 is tagged record
         V1 : Integer := 123;
         V2 : Integer := 234;
         V3 : Integer := 345;
      end record;

      procedure T1'Constructor (Self : in out T1);
      procedure T1'Constructor (Self : in out T1; Some_Value : Integer);
   end P;

   package body P is
      procedure T1'Constructor (Self : in out T1) is
      begin
         Self.V1 := 456;
      end T1'Constructor;

      procedure T1'Constructor (Self : in out T1; Some_Value : Integer) is
      begin
         Self.V1 := 567;
         Self.V2 := Some_Value;
      end T1'Constructor;
   end P;

   use P;

   Obj1 : T1;

   -- We don't use aggregates here; that feature is too advanced for this test.
   -- So expected value checks are performed one component at a time.

   pragma Assert (Obj1.V1 = 456);
   pragma Assert (Obj1.V2 = 234);
   pragma Assert (Obj1.V3 = 345);

   Obj2 : T1 := T1'Make;
   pragma Assert (Obj2 = Obj1);

   Obj3 : T1 := T1'Make (678);
   pragma Assert (Obj3.V1 = 567);
   pragma Assert (Obj3.V2 = 678);
   pragma Assert (Obj3.V3 = 345);

   type Ref is access T1;
   Ptr1                             : Ref := new T1;
   pragma Assert (Ptr1.all = Obj1);
   Ptr2                             : Ref := new T1' (T1'Make);
   pragma Assert (Ptr2.all = Obj2);
   Same_As_Ptr2_But_With_New_Syntax : Ref := new T1'Make;
   pragma Assert (Same_As_Ptr2_But_With_New_Syntax.all = Obj2);
   Ptr3                             : Ref := new T1' (T1'Make (678));
   pragma Assert (Ptr3.all = Obj3);
   Same_As_Ptr3_But_With_New_Syntax : Ref := new T1'Make (678);
   pragma Assert (Same_As_Ptr3_But_With_New_Syntax.all = Obj3);

begin
   null;
end Constructors_001;
