pragma Assertion_Level (Assert); -- ERROR: level name cannot match an assertion kind
pragma Assertion_Level (Static_Predicate); -- ERROR: level name cannot match an assertion kind
pragma Assertion_Level (Dynamic_Predicate); -- ERROR: level name cannot match an assertion kind
pragma Assertion_Level (Pre); -- ERROR: level name cannot match an assertion kind
pragma Assertion_Level (Post); -- ERROR: level name cannot match an assertion kind
pragma Assertion_Level (Type_Invariant); -- ERROR: level name cannot match an assertion kind
pragma Assertion_Level (Assert_And_Cut); -- ERROR: level name cannot match an assertion kind
pragma Assertion_Level (Assume); -- ERROR: level name cannot match an assertion kind
pragma Assertion_Level (Contract_Cases); -- ERROR: level name cannot match an assertion kind
pragma Assertion_Level (Debug); -- ERROR: level name cannot match an assertion kind
pragma Assertion_Level (Default_Initial_Condition); -- ERROR: level name cannot match an assertion kind
pragma Assertion_Level (Ghost); -- ERROR: level name cannot match an assertion kind
pragma Assertion_Level (Ghost_Predicate); -- ERROR: level name cannot match an assertion kind
pragma Assertion_Level (Initial_Condition); -- ERROR: level name cannot match an assertion kind
pragma Assertion_Level (Invariant); -- ERROR: level name cannot match an assertion kind
pragma Assertion_Level (Loop_Invariant); -- ERROR: level name cannot match an assertion kind
pragma Assertion_Level (Loop_Variant); -- ERROR: level name cannot match an assertion kind
pragma Assertion_Level (Postcondition); -- ERROR: level name cannot match an assertion kind
pragma Assertion_Level (Post_Class); -- ERROR: level name cannot match an assertion kind
pragma Assertion_Level (Precondition); -- ERROR: level name cannot match an assertion kind
pragma Assertion_Level (Pre_Class); -- ERROR: level name cannot match an assertion kind
pragma Assertion_Level (Predicate); -- ERROR: level name cannot match an assertion kind
pragma Assertion_Level (Refined_Post); -- ERROR: level name cannot match an assertion kind
pragma Assertion_Level (Statement_Assertions); -- ERROR: level name cannot match an assertion kind
pragma Assertion_Level (Subprogram_Variant); -- ERROR: level name cannot match an assertion kind
procedure Level is
begin
   null;
end Level;
