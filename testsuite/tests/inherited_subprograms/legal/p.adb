procedure P is
   package P is
      type T1 is null record;

      type T2 is new T1;
      --  Foo is primitive of T2, see RM 3.2.3(6)
      procedure Foo (Obj : in out T2; N : in Integer) is null;
      function Bar return T2 is (null record); -- Required by Aggregate aspect below

      type T3 is new T2
         with Aggregate => (Add_Unnamed => Foo,  -- OK
                            Empty       => Bar); -- OK
   end P;
begin null; end P;
