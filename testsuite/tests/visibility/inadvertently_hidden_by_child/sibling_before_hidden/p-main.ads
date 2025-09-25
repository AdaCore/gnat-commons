--  Child unit P.Project appears in the context clause list before
--  Standard.Project, nevertheless P.Project hides it.
with P.Project; -- WARNING: child unit "Project" hides compilation unit with the same name
with Project;

package P.Main is
   procedure Bar renames Project.Bar; -- ERROR: "Bar" not declared in "Project"
end P.Main;
