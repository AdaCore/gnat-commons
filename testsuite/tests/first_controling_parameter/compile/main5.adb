procedure Main5 is
   pragma Extensions_Allowed (All_Extensions);
   --  2024/gnat-607_first_controlling_parameter_01/testb04i
   package Ifaces1 is
      type Iface is interface
        with First_Controlling_Parameter;

      procedure Prim1 (Obj : Iface; V : Integer) is abstract;        -- OK
      function  Prim2 (V : Iface) return Iface'Class is abstract;    -- OK

      procedure Not_Prim1   -- ERROR: not a dispatching primitive
        (V : Integer; Obj : Iface) is abstract;
      function  Not_Prim2   -- ERROR: not a dispatching primitive
        (V : Integer; Obj : Iface) return Natural is abstract;

      function  Not_Prim3 (V : Iface) return Iface is abstract;      -- ERROR: disallows returning a non-class-wide interface type
      function  Not_Prim4 return Iface is abstract;                  -- ERROR: not a dispatching primitive
      function  Not_Prim5 (Data : Integer) return Iface is abstract; -- ERROR: not a dispatching primitive
   end;

   package Ifaces2 is
      type Iface is interface;
      pragma First_Controlling_Parameter (Iface);

      procedure Prim1 (Obj : Iface; V : Integer) is abstract;        -- OK
      function  Prim2 (V : Iface) return Iface'Class is abstract;    -- OK

      procedure Not_Prim1   -- ERROR: not a dispatching primitive
        (V : Integer; Obj : Iface) is abstract;
      function  Not_Prim2   -- ERROR: not a dispatching primitive
        (V : Integer; Obj : Iface) return Natural is abstract;

      function  Not_Prim3 (V : Iface) return Iface is abstract;      -- ERROR: disallows returning a non-class-wide interface
      function  Not_Prim4 return Iface is abstract;                  -- ERROR: not a dispatching primitive
      function  Not_Prim5 (Data : Integer) return Iface is abstract; -- ERROR: not a dispatching primitive
   end;
   -- end b04i

begin
   null;
end Main5;
