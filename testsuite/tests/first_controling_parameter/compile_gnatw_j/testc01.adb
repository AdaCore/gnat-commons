procedure Testc01 is
   package Testc01 is
      type T is tagged private
        with First_Controlling_Parameter;

   private
      type T is tagged null record;
      function NotPrim1 (V : Natural; Obj : T) return Natural; -- WARNING: not a dispatching primitive
      function NotPrim2 return T;
   end;

   package body Testc01 is
      function NotPrim1 (V : Natural; Obj : T) return Natural is
      begin
         return 0;
      end;
      function NotPrim2 return T is
         Obj : T;
      begin
         return Obj;
      end;
   end;

begin
   null;
end;
