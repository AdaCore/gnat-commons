procedure Testc03 is

   package Testc03 is
      type Root is tagged private;

      procedure P (V : Integer; V2 : Root);
      -- Primitive

      type Child is tagged private
        with First_Controlling_Parameter;

   private
      type Root is tagged null record;
      type Child is new Root with null record;

      overriding
      procedure P (V : Integer; V2 : Child);
      -- Primitive

      procedure P2 (V : Integer; V2 : Child);  -- WARNING: not a dispatching primitive
      -- NOT Primitive

      function F return Child; -- NOT Primitive

      function F2 (V : Child) return Child;
      -- Primitive, but only controlling on the first parameter
   end;

   package body Testc03 is
      procedure P (V : Integer; V2 : Root) is begin null; end;
      procedure P (V : Integer; V2 : Child) is begin null; end;
      procedure P2 (V : Integer; V2 : Child) is begin null; end;

      function F return Child is
         Obj : Child;
      begin
         return Obj;
      end;

      function F2 (V : Child) return Child is
         Obj : Child;
      begin
         return Obj;
      end;
   end;

begin
   null;
end;
