procedure Testc07i is

   package Testc07i is
      type I1 is synchronized interface with First_Controlling_Parameter;
      function Prim (Obj : I1; N : Natural) return Natural is abstract;

      type I2 is synchronized interface; --  regular interface type
      function Prim (Obj : I2) return Float is abstract;

      type I3 is synchronized interface and I1 and I2;   -- WARNING: implicitly inherits aspect First_Controlling_Parameter
      type I4 is synchronized interface and I2 and I1;   -- WARNING: implicitly inherits aspect First_Controlling_Parameter
      --  if an interface type has the First_Controlling_Parameter aspect
      --  specified, then any interface or tagged type deriving from it
      --  should have the aspect explicitly specified as well

      type I5 is synchronized interface
        and I1 and I2 with First_Controlling_Parameter; -- OK
      type I6 is synchronized interface
        and I2 and I1 with First_Controlling_Parameter; -- OK

      type I7 is synchronized interface
         and I1 and I2;                    -- OK (confirming pragma present)
      type I8 is synchronized interface
         and I2 and I1;                    -- OK (confirming pragma present)

      pragma First_Controlling_Parameter (I7);
      pragma First_Controlling_Parameter (I8);

      task type T1 is new I5 with              -- WARNING: implicitly inherits aspect First_Controlling_Parameter
      end T1;
      function Prim (Obj : T1) return Float;
      function Prim (Obj : T1; N : Natural) return Natural;

      task type T2 is new I5 with              -- OK (confirming pragma present)
      end T2;
      function Prim (Obj : T2) return Float;
      function Prim (Obj : T2; N : Natural) return Natural;
      pragma First_Controlling_Parameter (T2);
      --  May be placed anywhere in the same list of declarations of the
      --  referenced type.

      task type T3 with First_Controlling_Parameter is new I5 with     -- OK
      end T3;
      function Prim (Obj : T3) return Float;
      function Prim (Obj : T3; N : Natural) return Natural;

      --
      protected type T4 is new I6 with -- WARNING: implicitly inherits aspect First_Controlling_Parameter
      end T4;
      function Prim (Obj : T4) return Float;
      function Prim (Obj : T4; N : Natural) return Natural;

      protected type T5 is new I6 with        -- OK (confirming pragma present)
      end T5;
      function Prim (Obj : T5) return Float;
      function Prim (Obj : T5; N : Natural) return Natural;
      pragma First_Controlling_Parameter (T5);

      protected type T6 with First_Controlling_Parameter is new I6 with -- OK
      end T6;
      function Prim (Obj : T6) return Float;
      function Prim (Obj : T6; N : Natural) return Natural;
   end Testc07i;


   package body Testc07i is
      task body T1 is begin null; end T1;
      function Prim (Obj : T1) return Float is begin return 0.0; end;
      function Prim (Obj : T1; N : Natural) return Natural is begin return 0; end;

      task body T2 is begin null; end T2;
      function Prim (Obj : T2) return Float is begin return 0.0; end;
      function Prim (Obj : T2; N : Natural) return Natural is begin return 0; end;

      task body T3 is begin null; end T3;
      function Prim (Obj : T3) return Float is begin return 0.0; end;
      function Prim (Obj : T3; N : Natural) return Natural is begin return 0; end;

      --

      protected body T4 is end T4;
      function Prim (Obj : T4) return Float is begin return 0.0; end;
      function Prim (Obj : T4; N : Natural) return Natural is begin return 0; end;

      protected body T5 is end T5;
      function Prim (Obj : T5) return Float is begin return 0.0; end;
      function Prim (Obj : T5; N : Natural) return Natural is begin return 0; end;

      protected body T6 is end T6;
      function Prim (Obj : T6) return Float is begin return 0.0; end;
      function Prim (Obj : T6; N : Natural) return Natural is begin return 0; end;
   end;

begin
   null;
end;
