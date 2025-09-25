pragma Assertion_Level (L);
procedure P is
   pragma Assertion_Policy (L => Check);
   package Pack with Ghost => L is
      type T is new Integer;
      subtype S is T with Predicate => (L => S /= 0);

      Y : S := 0; -- WARNING: static expression fails static predicate check on "S"
   end Pack;

begin
   null;
end;
