pragma Assertion_Level (L1);
pragma Assertion_Level (L2, Depends => (L1, Static));
package body My_P.C with SPARK_Mode is

   procedure My_Lemma is
      procedure Prove_My_Lemma with Ghost => Static;
      procedure Prove_My_Lemma is
      begin
         pragma Assert (False);
      end Prove_My_Lemma;
   begin
      Prove_My_Lemma;
   end My_Lemma;

end My_P.C;
