with Testc05i; use Testc05i;
with GNAT.IO;  use GNAT.IO;

procedure Testc05i_Main is
   procedure Test0 is
      Obj1 : DT1;
      ObjR : I1'Class := Root1(Obj1).Prim (N => 0);
   begin
      null;
   end;

   procedure Test1 is
      Obj1 : DT1;
      Obj2 : DT1 := Obj1.Prim;
      Obj3 : I1'Class := Obj1.Prim (N => 1);
   begin
      null;
   end;

   procedure Test2 is
      Obj1 : DT2;
      Obj2 : DT2 := Obj1.Prim;
      Obj3 : I1'Class := Obj1.Prim (N => 2);
   begin
      null;
   end;

begin
   Put_Line ("--- testc05i:test 0");
   Test0;
   Put_Line ("--- testc05i:test 1");
   Test1;
   Put_Line ("--- testc05i:test 2");
   Test2;
end;
