pragma Assertion_Level (Silver);
pragma Assertion_Level (Gold);
pragma Assertion_Policy (Check);
procedure Pre is
   procedure Foo1
   is
       pragma Pre (Silver => False);
       pragma Pre (Gold => False); -- ERROR: pragma "Pre" duplicates pragma declared at line 8
   begin
      null;
   end Foo1;

   procedure Foo2
   is
      pragma Pre (Silver => False);
      pragma Pre (False); -- ERROR: pragma "Pre" duplicates pragma declared at line 16
   begin
      null;
   end Foo2;

   procedure Foo3
   is
      pragma Pre (False);
      pragma Pre (Gold => False); -- ERROR: pragma "Pre" duplicates pragma declared at line 24
   begin
      null;
   end Foo3;

   procedure Foo4
   is
      pragma Pre (Silver => False, Gold => False);
      pragma Pre (Silver => False, Gold => False); -- ERROR: pragma "Pre" duplicates pragma declared at line 33
   begin
      null;
   end Foo4;

begin
   null;
end Pre;
