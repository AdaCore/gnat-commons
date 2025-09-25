pragma Assertion_Level (L1);
pragma Assertion_Level (L2, Depends => L1);
generic
package Ext with Spark_Mode is

   procedure Proc is null with Ghost => L2;

end Ext;
