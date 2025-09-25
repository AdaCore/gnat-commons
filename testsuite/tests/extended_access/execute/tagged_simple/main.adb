with Foo;    use Foo;
with Report; use Report;

procedure Main is
   T : Private_Type;
begin
   T := Create_Priv;
   Check (T);
end Main;
