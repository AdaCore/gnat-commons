procedure Testc02 is

   package Testc2a is
      type Root is tagged null record;
      function F return Root;                 -- Primitive

      type DT is new Root with null record
        with First_Controlling_Parameter;
      function F return DT;                   -- Primitive (overriding)
   end;

   package Testc2b is
      type Root is tagged null record;

      procedure P (V : Integer; V2 : Root);
      -- Primitive

      type Child is new Root with null record
        with First_Controlling_Parameter;

      function "+" (Left : Child; Right : Child) return Boolean;
      -- Primitive

      overriding
      procedure P (V : Integer; V2 : Child);  -- Primitive

      -- NOT Primitive
      procedure P2 (V : Integer; V2 : Child); -- WARNING: not a dispatching primitive
      function F return Child;                -- NOT Primitive

      function F2 (V : Child) return Child;
      -- Primitive, but only controlling on the first parameter
   end;

   package body Testc2a is
      function F return Root is
      begin
         return Obj : Root;
      end;
      function F return DT is
      begin
         return Obj : DT;
      end;
   end;

   package body Testc2b is
      procedure P (V : Integer; V2 : Root) is begin null; end;
      procedure P (V : Integer; V2 : Child) is begin null; end;
      procedure P2 (V : Integer; V2 : Child) is begin null; end;

      function "+" (Left : Child; Right : Child) return Boolean is
      begin
         return True;
      end;

      function F return Child is
      begin
         return Obj: Child;
      end;

      function F2 (V : Child) return Child is
      begin
         return Obj : Child;
      end;
   end;

begin
   null;
end;
