procedure Main4 is
   pragma Extensions_Allowed (All_Extensions);
   --  2024/gnat-607_first_controlling_parameter_01/testb03b
   generic
      type T is tagged private with First_Controlling_Parameter;
   package Gen is
       type V is new T with null record with First_Controlling_Parameter;

       type U is new T with null record;
       function Foo return U; -- Not a primitive

       type DT is new U with null record;
   end;

   package body Gen is
       function Foo return U is
          Obj : U;
       begin
          return Obj;
       end;
   end;

   type Root is tagged null record;
   package Inst is new Gen (Root);  -- ERROR: must be a First_Controlling_Parameter tagged type
   use Inst;

   Obj1 : Inst.U := Foo;
   Obj2 : Inst.DT := Foo;
   --  End B03b
begin
   null;
end Main4;
