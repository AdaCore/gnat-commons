package Testc05i2 is
   type I1 is interface with First_Controlling_Parameter;
   function Prim (Obj : I1; N : Natural) return I1'Class is abstract;

   type I2 is interface; --  regular interface type
   function Prim (Obj : I2) return I2 is abstract;

   type I5 is interface and I1 and I2 with First_Controlling_Parameter; -- OK
   --  Inherits 1 primitive from I1 with aspect
   --  Inherits 1 primitive from I2 without aspect
   --  type I5 has the aspect (and hence new interface primitives are checked)

   --  Derivation 2
   type Root2 is tagged null record;
   function Prim (Obj : Root2) return Root2;                  -- [1]
   function Prim (Obj : Root2; N : Natural) return I1'Class;  -- [2]

   type DT2 is new Root2 and I5 with record
      Data : Natural;
   end record with First_Controlling_Parameter;

   --  The inherited primitive (defined at [1]) must be overridden to return
   --  the tagged record type D2 which has an extra component (i.e. Data).

   function Prim (Obj : DT2) return DT2;                    -- covers I2.Prim

   --  I1.Prim & I5.Prim covered by the inherited primitive defined at [2]
end;
