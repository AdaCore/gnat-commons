pragma Assertion_Level (L1);
pragma Assertion_Level (L2, Depends => (L1, Static));
generic
package My_P.C with SPARK_Mode is

   procedure My_Lemma with Ghost => L2;

end My_P.C;
