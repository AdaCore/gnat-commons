procedure Main with SPARK_Mode is

   E : exception;

   procedure Conditional_Raise (B : Boolean) with
     Ghost,
     Post => not B,
     Exceptional_Cases => (E => B);

   procedure Conditional_Raise (B : Boolean) is
   begin
      if B then
         raise E;
      end if;
   end Conditional_Raise;
begin
   null;
end;
