--  Test that no error is reported compiling with -gnatX and
--  setting First_Controlling_Parameter to False

procedure Testc12 is

   package Ifaces1 is
      type Iface is interface
        with First_Controlling_Parameter => False;  -- Test

      procedure Prim1 (Obj : Iface; V : Integer) is abstract;
      function  Prim2 (V : Iface) return Iface'Class is abstract;

      procedure Not_Prim1
        (V : Integer; Obj : Iface) is abstract;
      function  Not_Prim2
        (V : Integer; Obj : Iface) return Natural is abstract;

      function  Not_Prim3 (V : Iface) return Iface is abstract;
      function  Not_Prim4 return Iface is abstract;
      function  Not_Prim5 (Data : Integer) return Iface is abstract;
   end;

   package Ifaces2 is
      type Iface is interface;
      pragma First_Controlling_Parameter (Iface, False); --  Test

      procedure Prim1 (Obj : Iface; V : Integer) is abstract;
      function  Prim2 (V : Iface) return Iface'Class is abstract;

      procedure Not_Prim1
        (V : Integer; Obj : Iface) is abstract;
      function  Not_Prim2
        (V : Integer; Obj : Iface) return Natural is abstract;

      function  Not_Prim3 (V : Iface) return Iface is abstract;
      function  Not_Prim4 return Iface is abstract;
      function  Not_Prim5 (Data : Integer) return Iface is abstract;
   end;

begin
   null;
end;
