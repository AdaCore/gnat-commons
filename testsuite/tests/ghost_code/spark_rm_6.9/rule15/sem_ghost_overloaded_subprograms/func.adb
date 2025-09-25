procedure Func is
   function F return access Integer with Ghost;
   function F return access Float;

   Dummy_Integer : constant Integer := 0 with Ghost;
   Dummy_Float   : constant Float   := 0.0;

   function F return access Integer is
   begin
      return null;
   end;

   function F return access Float is
   begin
      return null;
   end;
begin
   F.all := Dummy_Integer; --  ghost stuff
   F.all := Dummy_Float;   --  non-ghost stuff
end;
