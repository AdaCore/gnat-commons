with Report; use Report;

procedure Main is

   type My_Array is
     array
       (Integer range <>, Integer range <>, Integer range <>,
        Integer range <>) of Integer;

   type Some_Ext_Access is access all My_Array with
     Extended_Access;
         Some_Ptr : Some_Ext_Access;

   function Alloc_4d_Ext_Access
     (low0, high0, low1, high1, low2, high2, low3, high3 : Integer)
      return Some_Ext_Access with
     Import;

   procedure Free_4d_Ext_Access (Acc : Some_Ext_Access) with
     Import;

     Check_Counter : Integer := 0;
begin

   Some_Ptr := Alloc_4d_Ext_Access (0, 3, 0, 3, 0, 3, 0, 3);

   Report.Assert (Some_Ptr'First(1), 0);
   Report.Assert (Some_Ptr'Last(1), 3);

   Report.Assert (Some_Ptr'First(2), 0);
   Report.Assert (Some_Ptr'Last(2), 3);

   Report.Assert (Some_Ptr'First(3), 0);
   Report.Assert (Some_Ptr'Last(3), 3);

   Report.Assert (Some_Ptr'First(4), 0);
   Report.Assert (Some_Ptr'Last(4), 3);

   for I in Some_Ptr.all'Range (1) loop
      for J in Some_Ptr.all'Range (2) loop
         for K in Some_Ptr.all'Range (3) loop
            for L in Some_Ptr.all'Range (4) loop
               Report.Assert (Some_Ptr.all (I, J, K, L), Check_Counter);
               Check_Counter := Check_Counter + 1;
            end loop;
         end loop;
      end loop;
   end loop;
   Free_4d_Ext_Access (Some_Ptr);
end Main;
