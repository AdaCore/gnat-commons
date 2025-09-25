pragma Assertion_Level (L1);
pragma Assertion_Level (L2, Depends => (L1, Static));
package My_P with SPARK_Mode, Ghost => L1 is
end My_P;
