with GNAT.IO; use GNAT.IO;
package body Testc05i is
   function Prim (Obj : Root1) return Root1 is
   begin
      Put_Line ("Root1::Prim returning Root1");
      return Obj;
   end;

   function Prim (Obj : Root1; N : Natural) return I1'Class is
      Obj2 : DT1;
   begin
      Put_Line ("Root1::Prim1 returning I1'Class with N =" & N'Img);
      return Obj2;
   end;

   function Prim (Obj : DT1; N : Natural) return I1'Class is
   begin
      Put_Line ("DT1::Prim1 returning I1'Class with N =" & N'Img);
      return Obj;
   end;

   -- ---

   function Prim (Obj : DT2) return DT2 is
   begin
      Put_Line ("DT2::Prim returning DT2");
      return Obj;
   end;

   function Prim (Obj : DT2; N : Natural) return I1'Class is
   begin
      Put_Line ("DT2::Prim1 returning I1'Class with N =" & N'Img);
      return Obj;
   end;
end;
