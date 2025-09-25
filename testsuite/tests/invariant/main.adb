pragma Assertion_Policy (Invariant => Check);

procedure Main is
   X : Integer := 1;
   type R is new Integer with Predicate => X > 0;
   package Pack is
      type T is tagged private;
      procedure P (Arg1 : in out T; Arg2 : in out R) with
        Post       => X > 0,
        Post'Class => X > 0;
   private
      type T is tagged null record with Invariant => X > 0; --  THROWS: ADA.ASSERTIONS.ASSERTION_ERROR
   end Pack;
   package body Pack is
      procedure P (Arg1 : in out T; Arg2 : in out R) is
      begin
         null;
      end P;
   end Pack;
   use Pack;
   Y : T;
   Z : R := 2;
begin
   X := 0;
   P (Y, Z);
end Main;
