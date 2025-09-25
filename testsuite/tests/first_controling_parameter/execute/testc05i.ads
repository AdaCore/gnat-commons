package Testc05i is
   type I1 is interface with First_Controlling_Parameter;
   function Prim (Obj : I1; N : Natural) return I1'Class is abstract;

   type I2 is interface; --  regular interface type
   function Prim (Obj : I2) return I2 is abstract;

   type I3 is interface and I1 and I2;   -- WARNING
   type I4 is interface and I2 and I1;   -- WARNING
   --  if an interface type has the First_Controlling_Parameter aspect
   --  specified, then any interface or tagged type deriving from it
   --  should have the aspect explicitly specified as well

   type I5 is interface and I1 and I2 with First_Controlling_Parameter; -- OK
   type I6 is interface and I2 and I1 with First_Controlling_Parameter; -- OK

   type I7 is interface and I1 and I2;    -- OK (confirming pragma present)
   type I8 is interface and I2 and I1;    -- OK (confirming pragma present)

   pragma First_Controlling_Parameter (I7);
   pragma First_Controlling_Parameter (I8);

   --  Derivation 1
   type Root1 is tagged null record;
   function Prim (Obj : Root1) return Root1;
   function Prim (Obj : Root1; N : Natural) return I1'Class;

   type DT1 is new Root1 and I5 with null record with First_Controlling_Parameter;
   function Prim (Obj : DT1; N : Natural) return I1'Class;

   --  Derivation 2
   type Root2 is tagged null record;
   type DT2 is new Root1 and I5 with null record with First_Controlling_Parameter;
   function Prim (Obj : DT2) return DT2;
   function Prim (Obj : DT2; N : Natural) return I1'Class;
end;
