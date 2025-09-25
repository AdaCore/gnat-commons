--  Standard.Project appears in the context clause list before the child unit
--  P.Project, nevertheless it is hidden.
with Project;
with P.Project; -- WARNING: child unit "Project" hides compilation unit with the same name

package P.Main is
   procedure Bar renames Project.Bar; -- ERROR: "Bar" not declared in "Project"
end P.Main;
