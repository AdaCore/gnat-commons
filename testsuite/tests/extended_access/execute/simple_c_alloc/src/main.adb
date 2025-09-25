with Report;      use Report;

procedure Main is

   type My_Array is array (Natural range <>) of Integer;

   type Some_Ext_Access is access all My_Array with
     Extended_Access;
   Some_Ptr : Some_Ext_Access;

   function Alloc_1d_Ext_Access
     (low, high : Integer) return Some_Ext_Access with
     Import;

   procedure Free_1d_Ext_Access (Acc : Some_Ext_Access) with
     Import;

begin
   Some_Ptr := Alloc_1d_Ext_Access (1, 10);

   Report.Assert (Some_Ptr'First, 1);
   Report.Assert (Some_Ptr'Last, 10);

   for I in Some_Ptr.all'Range loop
      Report.Assert (Some_Ptr (I), I);
   end loop;

   Free_1d_Ext_Access (Some_Ptr);
end Main;
