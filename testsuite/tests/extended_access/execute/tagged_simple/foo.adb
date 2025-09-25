with Report; use Report;

package body Foo is
  Local_Array : aliased Integer_Array := [1, 2, 3];

  procedure Check (P : Private_Type) is
    Ptr : Acc renames P.Toto;
  begin
    Report.Assert (3, Ptr'Length);
    Report.Assert (1, Ptr (Ptr'First));
    Report.Assert (2, Ptr (Ptr'First + 1));
    Report.Assert (3, Ptr (Ptr'First + 2));
  end Check;

  function Create_Priv return Private_Type is
  begin
    return (Toto => Local_Array'Access);
  end Create_Priv;
end Foo;
