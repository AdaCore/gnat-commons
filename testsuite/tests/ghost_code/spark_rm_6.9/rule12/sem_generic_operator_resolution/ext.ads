pragma Assertion_Level (L);
with My_Types;
use My_Types;

generic
package Ext with Spark_Mode is

   procedure Test1 (I, J : Big_Integer)
   with Pre => I <= J;
   procedure Test1 (I, J : Big_Integer) is null;

   procedure Test2 (I, J : Big_Integer)
   with Pre => (L => I <= J);
   procedure Test2 (I, J : Big_Integer) is null;

   procedure Test3 (I, J : Big_Integer);
   pragma Pre (L => I <= J);
   procedure Test3 (I, J : Big_Integer) is null;

   procedure Test4 (I, J : Big_Integer);
   pragma Precondition (L => (Check => I <= J));
   procedure Test4 (I, J : Big_Integer) is null;

   procedure Test5 (I, J : Big_Integer);
   pragma Precondition (L => (I <= J, "Test"));
   procedure Test5 (I, J : Big_Integer) is null;

end Ext;
