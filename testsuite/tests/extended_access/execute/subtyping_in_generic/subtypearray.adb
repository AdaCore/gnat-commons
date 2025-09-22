with Pack;
with Report; use Report;

procedure Subtypearray is
begin
   Report.Assert (Pack.V.F(Pack.V.F'First));
   Report.Assert (not Pack.V.F(Pack.V.F'First + 1));
   Report.Assert (Pack.V.F(Pack.V.F'First + 2));
   Report.Assert (not Pack.V.F(Pack.V.F'First + 3));
end Subtypearray;
