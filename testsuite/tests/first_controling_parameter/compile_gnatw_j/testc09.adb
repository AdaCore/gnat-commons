procedure Testc09 is

   package Testc03 is
      type Root is tagged null record;
      procedure P (V : Integer; V2 : Root);  -- Primitive

      type D1 is new Root with null record with First_Controlling_Parameter;
      type D2 is new D1   with null record;
      type D3 is new D2   with null record;
      procedure Q (V : Integer; Obj : D3);   --  WARNING: not a dispatching primitive of.*?D3
   end;

   package body Testc03 is
      procedure P (V : Integer; V2 : Root) is begin null; end;
      procedure Q (V : Integer; Obj : D3) is begin null; end;
   end;

begin
   null;
end;
