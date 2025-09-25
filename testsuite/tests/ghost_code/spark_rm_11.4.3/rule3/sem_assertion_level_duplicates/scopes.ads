pragma Assertion_Level (A);

pragma Assertion_Level (B);

pragma Assertion_Level (C, Depends => A);

pragma Assertion_Level (C, Depends => B); -- ERROR: conflicting Assertion_Level definition for "C"

pragma Assertion_Level (D, Depends => [A, B]);
pragma Assertion_Level (D, Depends => [A, B]);
pragma Assertion_Level (D, Depends => [B, A]); -- ERROR: conflicting Assertion_Level definition for "D"

pragma Assertion_Level (D, Depends => [A, C]); -- ERROR: conflicting Assertion_Level definition for "D"
package Scopes is

end Scopes;
