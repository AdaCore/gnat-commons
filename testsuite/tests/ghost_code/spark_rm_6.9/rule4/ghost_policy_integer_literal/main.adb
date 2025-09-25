procedure Main (X : Boolean) is
   pragma Assertion_Policy (Ghost => Check);

   package Nested with Ghost is

      type My_Int is private with
        Integer_Literal => From_String;

      function From_String (Arg : String) return My_Int;

   private

      type My_Int is record
         X : Integer;
      end record;

      function From_String (Arg : String) return My_Int is
        (X => Integer'Value (Arg));

   end Nested;

begin
   null;
end Main;
