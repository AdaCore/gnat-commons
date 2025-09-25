procedure Main with Spark_Mode is
   function F return Boolean with Import, Ghost => Static;
begin
   pragma Assert (Runtime => F); -- ERROR: incompatible ghost policies in effect
end;
