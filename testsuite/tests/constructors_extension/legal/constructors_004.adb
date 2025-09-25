procedure Constructors_004 is
   pragma Assertion_Policy (Check);

   package Pkg1 is
      K1 : constant := 123;
      K2 : constant := 234;
      K3 : constant := 345;
      K4 : constant := 456;
      K5 : constant := 567;

      type T1 is tagged record
         T1_C1, T1_C2, T1_C3, T1_C4 : Integer := K1;
      end record;

      procedure T1'Constructor (Self : in out T1);
      procedure T1'Constructor (Self : in out T1; Int1 : Integer);
   end Pkg1;

   package body Pkg1 is
      procedure T1'Constructor (Self : in out T1)
      with Initialize => (T1_C2 => K2)
      is
      begin
         Self.T1_C3 := K4;
      end T1'Constructor;

      procedure T1'Constructor (Self : in out T1; Int1 : Integer)
      with Initialize => (T1_C2 => K3)
      is
      begin
         Self.T1_C3 := K5;
         Self.T1_C4 := Int1;
      end T1'Constructor;
   end Pkg1;

   package Pkg2 is
      K1 : constant := 111;
      K2 : constant := 222;
      K3 : constant := 333;
      K4 : constant := 444;
      K5 : constant := 555;
      K6 : constant := 666;

      type T2 is new Pkg1.T1 with record
         T2_C1 : Integer := (raise Program_Error);
         T2_C2 : Integer := K1;
         T2_C3 : Integer := K2;
      end record;

      procedure T2'Constructor (Self : in out T2);
      procedure T2'Constructor (Self : in out T2; Int2 : Integer);
   end Pkg2;

   package body Pkg2 is
      procedure T2'Constructor (Self : in out T2)
      with Initialize => (T2_C1 => K3)
      is
      begin
         -- implicit call to parent's constructor
         Self.T2_C2 := K5;
      end T2'Constructor;

      procedure T2'Constructor (Self : in out T2; Int2 : Integer)
      with Initialize => (T2_C1 => K4), Super => (Int2)
      is
      begin
         Self.T2_C2 := Int2;
      end T2'Constructor;
   end Pkg2;

   Obj1 : Pkg2.T2;
   Obj2 : Pkg2.T2 := Pkg2.T2'Make;
   Obj3 : Pkg2.T2 := Pkg2.T2'Make (Pkg2.K6);

begin
   -- We don't use aggregates here; that feature is too advanced for this test.
   -- So most expected value checks are performed one component at a time.

   pragma Assert (Pkg2."=" (Obj1, Obj2));

   pragma Assert (Obj1.T1_C1 = Pkg1.K1);
   pragma Assert (Obj1.T1_C2 = Pkg1.K2);
   pragma Assert (Obj1.T1_C3 = Pkg1.K4);
   pragma Assert (Obj1.T1_C4 = Pkg1.K1);
   pragma Assert (Obj1.T2_C1 = Pkg2.K3);
   pragma Assert (Obj1.T2_C2 = Pkg2.K5);
   pragma Assert (Obj1.T2_C3 = Pkg2.K2);

   pragma Assert (Obj3.T1_C1 = Pkg1.K1);
   pragma Assert (Obj3.T1_C2 = Pkg1.K3);
   pragma Assert (Obj3.T1_C3 = Pkg1.K5);
   pragma Assert (Obj3.T1_C4 = Pkg2.K6);
   pragma Assert (Obj3.T2_C1 = Pkg2.K4);
   pragma Assert (Obj3.T2_C2 = Pkg2.K6);
   pragma Assert (Obj3.T2_C3 = Pkg2.K2);
end Constructors_004;
