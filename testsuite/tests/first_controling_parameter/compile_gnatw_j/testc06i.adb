procedure Testc06i is

   package Testc06i is

      task type T1 with First_Controlling_Parameter is  -- WARNING: First_Controlling_Parameter has no effect
      end T1;

      type I1 is synchronized interface with First_Controlling_Parameter;
      procedure P (A : in out I1; Result : out Integer) is abstract;

      type I2 is synchronized interface;
      procedure Q (Result : out Integer; B : in out I2) is abstract; -- OK

      task type T2 with First_Controlling_Parameter is new I1 and I2 with
         entry P (Result : out Integer);
      end T2;
      overriding
      procedure Q (Result : out Integer; Obj : in out T2);          -- OK
      function Prim1 (Obj : in out T2; N : Natural) return Natural; -- OK
      function Prim2 (N : Natural; Obj : T2) return Natural; -- WARNING: not a dispatching primitive
      function Self return T2;                               -- FIXME: WARNING

      --

      protected type T3 with First_Controlling_Parameter is -- WARNING: First_Controlling_Parameter has no effect
      end T3;

      protected type T4 with First_Controlling_Parameter is new I1 and I2 with
         entry P (Result : out Integer);
      end T4;
      overriding
      procedure Q (Result : out Integer; Obj : in out T4);          -- OK
      function Prim1 (Obj : in out T4; N : Natural) return Natural; -- OK
      function Prim2 (N : Natural; Obj : T4) return Natural; -- WARNING: not a dispatching primitive
      function Self return T4;                               -- FIXME: WARNING
   end;

   package body Testc06i is

      task body T1 is
      begin
         null;
      end T1;

      task body T2 is
      begin
         accept P (Result : out Integer) do
            Result := 20;
         end P;
      end T2;

      procedure Q (Result : out Integer; Obj : in out T2) is
      begin
         Result := 0;
      end;

      function Prim1 (Obj : in out T2; N : Natural) return Natural is
      begin
         return 0;
      end;

      function Prim2 (N : Natural; Obj : T2) return Natural is
      begin
         return 0;
      end;

      function Self return T2 is
      begin
         return Obj : T2;
      end;

      ---

      protected body T3 is
      end T3;

      protected body T4 is
         entry P (Result : out Integer) when True is
         begin
            Result := 20;
         end P;
      end T4;

      overriding
      procedure Q (Result : out Integer; Obj : in out T4) is
      begin
         Result := 0;
      end;

      function Prim1 (Obj : in out T4; N : Natural) return Natural is
      begin
         return 0;
      end;

      function Prim2 (N : Natural; Obj : T4) return Natural is
      begin
         return 0;
      end;

      function Self return T4 is
      begin
         return Obj : T4;
      end;
   end;

begin
   null;
end;
