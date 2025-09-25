--  Technically the following is fine. Dependency on Runtime does not force the
--  level to be always checked. Whereas dependency on Static means that it has
--  to be ignored always.
pragma Assertion_Level (Nonsense, Depends => [Static, Runtime]);
procedure Depends7 is
begin
   null;
end Depends7;
