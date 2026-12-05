------------------------------------------------------------------------------
--                                                                          --
--                         GNAT COMPILER COMPONENTS                         --
--                                                                          --
--          E R R I D . D I A G N O S T I C _ R E P O S I T O R Y           --
--                                                                          --
--                                 S p e c                                  --
--                                                                          --
--         Copyright (C) 1992-2026, Free Software Foundation, Inc.          --
--                                                                          --
-- GNAT is free software;  you can  redistribute it  and/or modify it under --
-- terms of the  GNU General Public License as published  by the Free Soft- --
-- ware  Foundation;  either version 3,  or (at your option) any later ver- --
-- sion.  GNAT is distributed in the hope that it will be useful, but WITH- --
-- OUT ANY WARRANTY;  without even the  implied warranty of MERCHANTABILITY --
-- or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU General Public License --
-- for  more details.  You should have  received  a copy of the GNU General --
-- Public License  distributed with GNAT; see file COPYING3.  If not, go to --
-- http://www.gnu.org/licenses for a complete copy of the license.          --
--                                                                          --
-- GNAT was originally developed  by the GNAT team at  New York University. --
-- Extensive contributions were provided by Ada Core Technologies Inc.      --
--                                                                          --
------------------------------------------------------------------------------

with Rident; use Rident;
with Types;  use Types;

package Errid.Diagnostic_Repository is
   type Diagnostic_Entry_Type is record
      Status : Status_Type := Active;

      Human_Id : String_Ptr := null;
      --  A human readable code for the diagnostic. If the diagnostic has a
      --  switch with a human id then the human_id of the switch shall be used
      --  in SARIF reports.

      Switch : Switch_Id := No_Switch_Id;
      --  The switch that controls the diagnostic message.

      Restriction : Restriction_Id := Not_A_Restriction_Id;
      --  The restriction associated with the diagnostic message.
   end record;

   type Diagnostics_Registry_Type is
     array (Diagnostic_Id) of Diagnostic_Entry_Type;

   --  Include the diagnostic entries for every diagnostic id.
   --  The entries should include:
   --  * Whether the diagnostic with this id is active or not
   --  * The human-readable name for the diagnostic for SARIF reports
   --  * The switch id for the diagnostic if the diagnostic is linked to any
   --    compiler switch
   --  * The documentation file for the diagnostic written in the MD format.
   --    The documentation file should include:
   --    - The diagnostic id
   --    - A short description of the diagnostic
   --    - A minimal example of the code that triggers the diagnostic
   --    - An explanation of why the diagnostic was triggered
   --    - A suggestion on how to fix the issue
   --    - Optionally additional information
   --    TODO: the mandatory fields for the documentation file could be changed

   Diagnostic_Entries : constant Diagnostics_Registry_Type :=
     (No_Diagnostic_Id => <>,
      GNAT0001         =>
        (Status      => Active,
         Human_Id    => new String'("Default_Iterator_Not_Primitive_Error"),
         Switch      => No_Switch_Id,
         Restriction => Not_A_Restriction_Id),
      GNAT0002         =>
        (Status      => Active,
         Human_Id    => new String'("Invalid_Operand_Types_General_Error"),
         Switch      => No_Switch_Id,
         Restriction => Not_A_Restriction_Id),
      GNAT0003         =>
        (Status      => Active,
         Human_Id    => new String'("Pragma_No_Effect_With_Lock_Free_Warning"),
         Switch      => No_Switch_Id,
         Restriction => Not_A_Restriction_Id),
      GNAT0004         =>
        (Status      => Active,
         Human_Id    => new String'("End_Loop_Expected_Error"),
         Switch      => No_Switch_Id,
         Restriction => Not_A_Restriction_Id),
      GNAT0005         =>
        (Status      => Active,
         Human_Id    => new String'("Representation_Too_Late_Error"),
         Switch      => No_Switch_Id,
         Restriction => Not_A_Restriction_Id),
      GNAT0006         =>
        (Status      => Active,
         Human_Id    => new String'("Mixed_Container_Aggregate_Error"),
         Switch      => No_Switch_Id,
         Restriction => Not_A_Restriction_Id),
      GNAT0007         =>
        (Status      => Active,
         Human_Id    => new String'("Volatile_Not_Modifed_Warning"),
         Switch      => gnatwk,
         Restriction => Not_A_Restriction_Id),
      GNAT0008         =>
        (Status      => Active,
         Human_Id    => new String'("Variable_Not_Modifed_Warning"),
         Switch      => gnatwk,
         Restriction => Not_A_Restriction_Id),
      GNAT0009         =>
        (Status      => Active,
         Human_Id    => new String'("In_Out_Not_Modifed_Warning"),
         Switch      => gnatwk,
         Restriction => Not_A_Restriction_Id),
      GNAT0010         =>
        (Status      => Active,
         Human_Id    => new String'("Simple_Barriers_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => Simple_Barriers),
      GNAT0011         =>
        (Status      => Active,
         Human_Id    => new String'("Pure_Barriers_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => Pure_Barriers),
      GNAT0012         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Abort_Statements_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Abort_Statements),
      GNAT0013         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Access_Parameter_Allocators_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Access_Parameter_Allocators),
      GNAT0014         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Access_Subprograms_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Access_Subprograms),
      GNAT0015         =>
        (Status      => Active,
         Human_Id    => new String'("No_Allocators_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Allocators),
      GNAT0016         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Anonymous_Allocators_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Anonymous_Allocators),
      GNAT0017         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Asynchronous_Control_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Asynchronous_Control),
      GNAT0018         =>
        (Status      => Active,
         Human_Id    => new String'("No_Calendar_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Calendar),
      GNAT0019         =>
        (Status      => Active,
         Human_Id    => new String'("No_Coextensions_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Coextensions),
      GNAT0020         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Default_Stream_Attributes_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Default_Stream_Attributes),
      GNAT0021         =>
        (Status      => Active,
         Human_Id    => new String'("No_Delay_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Delay),
      GNAT0022         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Direct_Boolean_Operators_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Direct_Boolean_Operators),
      GNAT0023         =>
        (Status      => Active,
         Human_Id    => new String'("No_Dispatch_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Dispatch),
      GNAT0024         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Dispatching_Calls_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Dispatching_Calls),
      GNAT0025         =>
        (Status      => Active,
         Human_Id    =>
           new String'
             ("No_Dynamic_Accessibility_Checks_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Dynamic_Accessibility_Checks),
      GNAT0026         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Dynamic_Attachment_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Dynamic_Attachment),
      GNAT0027         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Dynamic_CPU_Assignment_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Dynamic_CPU_Assignment),
      GNAT0028         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Dynamic_Priorities_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Dynamic_Priorities),
      GNAT0029         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Enumeration_Maps_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Enumeration_Maps),
      GNAT0030         =>
        (Status      => Active,
         Human_Id    =>
           new String'
             ("No_Entry_Calls_In_Elaboration_Code_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Entry_Calls_In_Elaboration_Code),
      GNAT0031         =>
        (Status      => Active,
         Human_Id    => new String'("No_Entry_Queue_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Entry_Queue),
      GNAT0032         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Exception_Handlers_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Exception_Handlers),
      GNAT0033         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Exception_Propagation_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Exception_Propagation),
      GNAT0034         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Exception_Registration_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Exception_Registration),
      GNAT0035         =>
        (Status      => Active,
         Human_Id    => new String'("No_Exceptions_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Exceptions),
      GNAT0036         =>
        (Status      => Active,
         Human_Id    => new String'("No_Finalization_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Finalization),
      GNAT0037         =>
        (Status      => Active,
         Human_Id    => new String'("No_Fixed_IO_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Fixed_IO),
      GNAT0038         =>
        (Status      => Active,
         Human_Id    => new String'("No_Fixed_Point_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Fixed_Point),
      GNAT0039         =>
        (Status      => Active,
         Human_Id    => new String'("No_Floating_Point_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Floating_Point),
      GNAT0040         =>
        (Status      => Active,
         Human_Id    => new String'("No_IO_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_IO),
      GNAT0041         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Implicit_Conditionals_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Implicit_Conditionals),
      GNAT0042         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Implicit_Dynamic_Code_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Implicit_Dynamic_Code),
      GNAT0043         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Implicit_Heap_Allocations_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Implicit_Heap_Allocations),
      GNAT0044         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Implicit_Task_Allocations_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Implicit_Task_Allocations),
      GNAT0045         =>
        (Status      => Active,
         Human_Id    =>
           new String'
             ("No_Implicit_Protected_Object_Allocations"
              & "_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Implicit_Protected_Object_Allocations),
      GNAT0046         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Initialize_Scalars_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Initialize_Scalars),
      GNAT0047         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Local_Tagged_Types_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Local_Tagged_Types),
      GNAT0048         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Local_Allocators_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Local_Allocators),
      GNAT0049         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Local_Timing_Events_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Local_Timing_Events),
      GNAT0050         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Local_Protected_Objects_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Local_Protected_Objects),
      GNAT0051         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Long_Long_Integers_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Long_Long_Integers),
      GNAT0052         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Multiple_Elaboration_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Multiple_Elaboration),
      GNAT0053         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Nested_Finalization_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Nested_Finalization),
      GNAT0054         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Protected_Type_Allocators_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Protected_Type_Allocators),
      GNAT0055         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Protected_Types_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Protected_Types),
      GNAT0056         =>
        (Status      => Active,
         Human_Id    => new String'("No_Recursion_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Recursion),
      GNAT0057         =>
        (Status      => Active,
         Human_Id    => new String'("No_Reentrancy_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Reentrancy),
      GNAT0058         =>
        (Status      => Active,
         Human_Id    => new String'("No_Relative_Delay_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Relative_Delay),
      GNAT0059         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Requeue_Statements_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Requeue_Statements),
      GNAT0060         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Secondary_Stack_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Secondary_Stack),
      GNAT0061         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Select_Statements_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Select_Statements),
      GNAT0062         =>
        (Status      => Active,
         Human_Id    =>
           new String'
             ("No_Specific_Termination_Handlers_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Specific_Termination_Handlers),
      GNAT0063         =>
        (Status      => Active,
         Human_Id    =>
           new String'
             ("No_Standard_Allocators_After_Elaboration"
              & "_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Standard_Allocators_After_Elaboration),
      GNAT0064         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Standard_Storage_Pools_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Standard_Storage_Pools),
      GNAT0065         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Stream_Optimizations_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Stream_Optimizations),
      GNAT0066         =>
        (Status      => Active,
         Human_Id    => new String'("No_Streams_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Streams),
      GNAT0067         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Tagged_Type_Registration_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Tagged_Type_Registration),
      GNAT0068         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Task_Allocators_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Task_Allocators),
      GNAT0069         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Task_Attributes_Package_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Task_Attributes_Package),
      GNAT0070         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Task_At_Interrupt_Priority_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Task_At_Interrupt_Priority),
      GNAT0071         =>
        (Status      => Active,
         Human_Id    => new String'("No_Task_Hierarchy_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Task_Hierarchy),
      GNAT0072         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Task_Hierarchy_Implicit_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Task_Hierarchy_Implicit),
      GNAT0073         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Task_Termination_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Task_Termination),
      GNAT0074         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Tasks_Unassigned_To_CPU_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Tasks_Unassigned_To_CPU),
      GNAT0075         =>
        (Status      => Active,
         Human_Id    => new String'("No_Tasking_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Tasking),
      GNAT0076         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Terminate_Alternatives_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Terminate_Alternatives),
      GNAT0077         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Unchecked_Access_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Unchecked_Access),
      GNAT0078         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Unchecked_Conversion_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Unchecked_Conversion),
      GNAT0079         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Unchecked_Deallocation_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Unchecked_Deallocation),
      GNAT0080         =>
        (Status      => Active,
         Human_Id    => new String'("Static_Priorities_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => Static_Priorities),
      GNAT0081         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Static_Storage_Size_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => Static_Storage_Size),
      GNAT0082         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Default_Initialization_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Default_Initialization),
      GNAT0083         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Immediate_Reclamation_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => Immediate_Reclamation),
      GNAT0084         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Dynamic_Sized_Objects_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Dynamic_Sized_Objects),
      GNAT0085         =>
        (Status      => Active,
         Human_Id    =>
           new String'
             ("No_Implementation_Aspect_Specifications_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Implementation_Aspect_Specifications),
      GNAT0086         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Implementation_Attributes_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Implementation_Attributes),
      GNAT0087         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Implementation_Identifiers_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Implementation_Identifiers),
      GNAT0088         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Implementation_Pragmas_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Implementation_Pragmas),
      GNAT0089         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Implementation_Restrictions_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Implementation_Restrictions),
      GNAT0090         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Implementation_Units_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Implementation_Units),
      GNAT0091         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Implicit_Aliasing_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Implicit_Aliasing),
      GNAT0092         =>
        (Status      => Active,
         Human_Id    => new String'("No_Implicit_Loops_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Implicit_Loops),
      GNAT0093         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Elaboration_Code_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Elaboration_Code),
      GNAT0094         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Obsolescent_Features_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Obsolescent_Features),
      GNAT0095         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Unrecognized_Aspects_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Unrecognized_Aspects),
      GNAT0096         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Unrecognized_Pragmas_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Unrecognized_Pragmas),
      GNAT0097         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Wide_Characters_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Wide_Characters),
      GNAT0098         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Static_Dispatch_Tables_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => Static_Dispatch_Tables),
      GNAT0099         =>
        (Status      => Active,
         Human_Id    => new String'("SPARK_05_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => SPARK_05),
      GNAT0100         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Specification_Of_Aspect_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Specification_Of_Aspect),
      GNAT0101         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Use_Of_Attribute_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Use_Of_Attribute),
      GNAT0102         =>
        (Status      => Active,
         Human_Id    => new String'("No_Use_Of_Pragma_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Use_Of_Pragma),
      GNAT0103         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Max_Protected_Entries_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => Max_Protected_Entries),
      GNAT0104         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Max_Select_Alternatives_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => Max_Select_Alternatives),
      GNAT0105         =>
        (Status      => Active,
         Human_Id    => new String'("Max_Task_Entries_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => Max_Task_Entries),
      GNAT0106         =>
        (Status      => Active,
         Human_Id    => new String'("Max_Tasks_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => Max_Tasks),
      GNAT0107         =>
        (Status      => Active,
         Human_Id    =>
           new String'
             ("Max_Asynchronous_Select_Nesting_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => Max_Asynchronous_Select_Nesting),
      GNAT0108         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Max_Entry_Queue_Length_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => Max_Entry_Queue_Length),
      GNAT0109         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Max_Storage_At_Blocking_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => Max_Storage_At_Blocking),

      --  Style check diagnostics (gnatya .. gnatyz, gnatyaa, gnatybb, etc.)

      GNAT0110         =>
        (Status      => Active,
         Human_Id    => new String'("Mixed_Case_Attribute_Casing_Style"),
         Switch      => gnatya,
         Restriction => Not_A_Restriction_Id),
      GNAT0111         =>
        (Status      => Active,
         Human_Id    =>
           new String'("One_Dim_Index_Number_Not_Allowed_Style"),
         Switch      => gnatyaa,
         Restriction => Not_A_Restriction_Id),
      GNAT0112         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Multi_Dim_Index_Number_Required_Style"),
         Switch      => gnatyaa,
         Restriction => Not_A_Restriction_Id),
      GNAT0113         =>
        (Status      => Active,
         Human_Id    => new String'("Trailing_Spaces_Style"),
         Switch      => gnatyb,
         Restriction => Not_A_Restriction_Id),
      GNAT0114         =>
        (Status      => Active,
         Human_Id    => new String'("And_Then_Required_Style"),
         Switch      => gnatybb,
         Restriction => Not_A_Restriction_Id),
      GNAT0115         =>
        (Status      => Active,
         Human_Id    => new String'("Or_Else_Required_Style"),
         Switch      => gnatybb,
         Restriction => Not_A_Restriction_Id),
      GNAT0116         =>
        (Status      => Active,
         Human_Id    => new String'("Comment_Before_Space_Required_Style"),
         Switch      => gnatyc,
         Restriction => Not_A_Restriction_Id),
      GNAT0117         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Comment_After_Dash_Space_Required_Style"),
         Switch      => gnatyc,
         Restriction => Not_A_Restriction_Id),
      GNAT0118         =>
        (Status      => Active,
         Human_Id    => new String'("Comment_Single_Space_Required_Style"),
         Switch      => gnatycc,
         Restriction => Not_A_Restriction_Id),
      GNAT0119         =>
        (Status      => Active,
         Human_Id    => new String'("Comment_Two_Spaces_Required_Style"),
         Switch      => gnatyc,
         Restriction => Not_A_Restriction_Id),
      GNAT0120         =>
        (Status      => Active,
         Human_Id    => new String'("Comment_Second_Space_Required_Style"),
         Switch      => gnatyc,
         Restriction => Not_A_Restriction_Id),
      GNAT0121         =>
        (Status      => Active,
         Human_Id    => new String'("Incorrect_Line_Terminator_Style"),
         Switch      => gnatyd,
         Restriction => Not_A_Restriction_Id),
      GNAT0122         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Mixed_Case_Decl_Capitalization_Style"),
         Switch      => gnatydd,
         Restriction => Not_A_Restriction_Id),
      GNAT0123         =>
        (Status      => Active,
         Human_Id    => new String'("End_Label_Required_Style"),
         Switch      => gnatye,
         Restriction => Not_A_Restriction_Id),
      GNAT0124         =>
        (Status      => Active,
         Human_Id    => new String'("Exit_Label_Required_Style"),
         Switch      => gnatye,
         Restriction => Not_A_Restriction_Id),
      GNAT0125         =>
        (Status      => Active,
         Human_Id    => new String'("Form_Feed_Not_Allowed_Style"),
         Switch      => gnatyf,
         Restriction => Not_A_Restriction_Id),
      GNAT0126         =>
        (Status      => Active,
         Human_Id    => new String'("Vertical_Tab_Not_Allowed_Style"),
         Switch      => gnatyf,
         Restriction => Not_A_Restriction_Id),
      GNAT0127         =>
        (Status      => Active,
         Human_Id    => new String'("Horizontal_Tab_Not_Allowed_Style"),
         Switch      => gnatyh,
         Restriction => Not_A_Restriction_Id),
      GNAT0128         =>
        (Status      => Active,
         Human_Id    => new String'("Misplaced_Then_Style"),
         Switch      => gnatyi,
         Restriction => Not_A_Restriction_Id),
      GNAT0129         =>
        (Status      => Active,
         Human_Id    => new String'("Mode_In_Not_Allowed_Style"),
         Switch      => gnatyii,
         Restriction => Not_A_Restriction_Id),
      GNAT0130         =>
        (Status      => Active,
         Human_Id    => new String'("Reserved_Word_Not_Lowercase_Style"),
         Switch      => gnatyk,
         Restriction => Not_A_Restriction_Id),
      GNAT0131         =>
        (Status      => Active,
         Human_Id    => new String'("Bad_Column_Style"),
         Switch      => gnaty,
         Restriction => Not_A_Restriction_Id),
      GNAT0132         =>
        (Status      => Active,
         Human_Id    => new String'("Bad_Indentation_Style"),
         Switch      => gnaty,
         Restriction => Not_A_Restriction_Id),
      GNAT0133         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Compilation_Unit_Incorrect_Layout_Style"),
         Switch      => gnatyl,
         Restriction => Not_A_Restriction_Id),
      GNAT0134         =>
        (Status      => Active,
         Human_Id    => new String'("Token_Wrong_Column_Style"),
         Switch      => gnatyl,
         Restriction => Not_A_Restriction_Id),
      GNAT0135         =>
        (Status      => Active,
         Human_Id    => new String'("Begin_Wrong_Column_Style"),
         Switch      => gnatyl,
         Restriction => Not_A_Restriction_Id),
      GNAT0136         =>
        (Status      => Active,
         Human_Id    => new String'("Private_Wrong_Column_Style"),
         Switch      => gnatyl,
         Restriction => Not_A_Restriction_Id),
      GNAT0137         =>
        (Status      => Active,
         Human_Id    => new String'("End_Wrong_Column_Style"),
         Switch      => gnatyl,
         Restriction => Not_A_Restriction_Id),
      GNAT0138         =>
        (Status      => Active,
         Human_Id    => new String'("Scope_Incorrect_Layout_Style"),
         Switch      => gnatyl,
         Restriction => Not_A_Restriction_Id),
      GNAT0139         =>
        (Status      => Active,
         Human_Id    => new String'("Max_Nesting_Level_Exceeded_Style"),
         Switch      => gnatyll,
         Restriction => Not_A_Restriction_Id),
      GNAT0140         =>
        (Status      => Active,
         Human_Id    => new String'("Line_Too_Long_Style"),
         Switch      => gnatymm,
         Restriction => Not_A_Restriction_Id),
      GNAT0141         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Standard_Identifier_Bad_Casing_Style"),
         Switch      => gnatyn,
         Restriction => Not_A_Restriction_Id),
      GNAT0142         =>
        (Status      => Active,
         Human_Id    => new String'("Subprogram_Not_In_Alpha_Order_Style"),
         Switch      => gnatyo,
         Restriction => Not_A_Restriction_Id),
      GNAT0143         =>
        (Status      => Active,
         Human_Id    => new String'("Missing_Overriding_In_Body_Style"),
         Switch      => gnatyoo,
         Restriction => Not_A_Restriction_Id),
      GNAT0144         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Missing_Overriding_Abstract_Declaration_Style"),
         Switch      => gnatyoo,
         Restriction => Not_A_Restriction_Id),
      GNAT0145         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Missing_Overriding_In_Declaration_Style"),
         Switch      => gnatyoo,
         Restriction => Not_A_Restriction_Id),
      GNAT0146         =>
        (Status      => Active,
         Human_Id    => new String'("Mixed_Case_Pragma_Casing_Style"),
         Switch      => gnatyp,
         Restriction => Not_A_Restriction_Id),
      GNAT0147         =>
        (Status      => Active,
         Human_Id    => new String'("Bad_Reference_Casing_Style"),
         Switch      => gnatyr,
         Restriction => Not_A_Restriction_Id),
      GNAT0148         =>
        (Status      => Active,
         Human_Id    => new String'("Subprogram_Body_Without_Spec_Style"),
         Switch      => gnatys,
         Restriction => Not_A_Restriction_Id),
      GNAT0149         =>
        (Status      => Active,
         Human_Id    => new String'("Statement_After_Then_Style"),
         Switch      => gnatyss,
         Restriction => Not_A_Restriction_Id),
      GNAT0150         =>
        (Status      => Active,
         Human_Id    => new String'("Statement_After_Else_Style"),
         Switch      => gnatyss,
         Restriction => Not_A_Restriction_Id),
      GNAT0151         =>
        (Status      => Active,
         Human_Id    => new String'("Not_In_Single_Space_Style"),
         Switch      => gnatytt,
         Restriction => Not_A_Restriction_Id),
      GNAT0152         =>
        (Status      => Active,
         Human_Id    => new String'("Token_Space_Not_Allowed_Style"),
         Switch      => gnatytt,
         Restriction => Not_A_Restriction_Id),
      GNAT0153         =>
        (Status      => Active,
         Human_Id    => new String'("Token_Space_Required_Style"),
         Switch      => gnatytt,
         Restriction => Not_A_Restriction_Id),
      GNAT0154         =>
        (Status      => Active,
         Human_Id    => new String'("Blank_Line_At_End_Style"),
         Switch      => gnatyu,
         Restriction => Not_A_Restriction_Id),
      GNAT0155         =>
        (Status      => Active,
         Human_Id    => new String'("Blank_Lines_At_End_Style"),
         Switch      => gnatyu,
         Restriction => Not_A_Restriction_Id),
      GNAT0156         =>
        (Status      => Active,
         Human_Id    => new String'("Multiple_Blank_Lines_Style"),
         Switch      => gnatyu,
         Restriction => Not_A_Restriction_Id),
      GNAT0157         =>
        (Status      => Active,
         Human_Id    => new String'("Redundant_Parentheses_Style"),
         Switch      => gnatyx,
         Restriction => Not_A_Restriction_Id),
      GNAT0158         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Redundant_Parentheses_Precedence_Style"),
         Switch      => gnatyz,
         Restriction => Not_A_Restriction_Id),
      GNAT0159         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Obsolescent_Restriction_Identifier_Warning"),
         Switch      => gnatwj,
         Restriction => Not_A_Restriction_Id),
      GNAT0160         =>
        (Status      => Active,
         Human_Id    => new String'("Obsolescent_Colon_Notation_Warning"),
         Switch      => gnatwj,
         Restriction => Not_A_Restriction_Id),
      GNAT0161         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Obsolescent_Percent_Char_Notation_Warning"),
         Switch      => gnatwj,
         Restriction => Not_A_Restriction_Id),
      GNAT0162         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Obsolescent_Exclamation_Char_Notation_Warning"),
         Switch      => gnatwj,
         Restriction => Not_A_Restriction_Id),
      GNAT0163         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Obsolescent_Array_Aggregate_Syntax_Warning"),
         Switch      => gnatwj,
         Restriction => Not_A_Restriction_Id),
      GNAT0164         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Obsolescent_Constrained_Private_Type_Warning"),
         Switch      => gnatwj,
         Restriction => Not_A_Restriction_Id),
      GNAT0165         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Obsolescent_Update_Attribute_Warning"),
         Switch      => gnatwj,
         Restriction => Not_A_Restriction_Id),
      GNAT0166         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Obsolescent_Renamed_Predefined_Unit_Warning"),
         Switch      => gnatwj,
         Restriction => Not_A_Restriction_Id),
      GNAT0167         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Obsolescent_Numeric_Error_Ch11_Warning"),
         Switch      => gnatwj,
         Restriction => Not_A_Restriction_Id),
      GNAT0168         =>
        (Status      => Active,
         Human_Id    => new String'("Obsolescent_At_Clause_Warning"),
         Switch      => gnatwj,
         Restriction => Not_A_Restriction_Id),
      GNAT0169         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Obsolescent_Interrupt_Entry_Warning"),
         Switch      => gnatwj,
         Restriction => Not_A_Restriction_Id),
      GNAT0170         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Obsolescent_Task_Storage_Size_Clause_Warning"),
         Switch      => gnatwj,
         Restriction => Not_A_Restriction_Id),
      GNAT0171         =>
        (Status      => Active,
         Human_Id    => new String'("Obsolescent_Mod_Clause_Warning"),
         Switch      => gnatwj,
         Restriction => Not_A_Restriction_Id),
      GNAT0172         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Obsolescent_Digits_Constraint_Warning"),
         Switch      => gnatwj,
         Restriction => Not_A_Restriction_Id),
      GNAT0173         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Obsolescent_Delta_Constraint_Warning"),
         Switch      => gnatwj,
         Restriction => Not_A_Restriction_Id),
      GNAT0174         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Obsolescent_Numeric_Error_Exception_Choice_Warning"),
         Switch      => gnatwj,
         Restriction => Not_A_Restriction_Id),
      GNAT0175         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Obsolescent_Numeric_Error_Handler_Warning"),
         Switch      => gnatwj,
         Restriction => Not_A_Restriction_Id),
      GNAT0176         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Obsolescent_Cpp_Class_Pragma_Warning"),
         Switch      => gnatwj,
         Restriction => Not_A_Restriction_Id),
      GNAT0177         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Obsolescent_Cpp_Virtual_Pragma_Warning"),
         Switch      => gnatwj,
         Restriction => Not_A_Restriction_Id),
      GNAT0178         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Obsolescent_Cpp_Vtable_Pragma_Warning"),
         Switch      => gnatwj,
         Restriction => Not_A_Restriction_Id),
      GNAT0179         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Obsolescent_Interface_Pragma_Warning"),
         Switch      => gnatwj,
         Restriction => Not_A_Restriction_Id),
      GNAT0180         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Obsolescent_Interface_Name_Pragma_Warning"),
         Switch      => gnatwj,
         Restriction => Not_A_Restriction_Id),
      GNAT0181         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Obsolescent_Propagate_Exceptions_Pragma_Warning"),
         Switch      => gnatwj,
         Restriction => Not_A_Restriction_Id),
      GNAT0182         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Obsolescent_Ravenscar_Pragma_Warning"),
         Switch      => gnatwj,
         Restriction => Not_A_Restriction_Id),
      GNAT0183         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Obsolescent_Restricted_Run_Time_Pragma_Warning"),
         Switch      => gnatwj,
         Restriction => Not_A_Restriction_Id),
      GNAT0184         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Obsolescent_Task_Info_Pragma_Warning"),
         Switch      => gnatwj,
         Restriction => Not_A_Restriction_Id),
      GNAT0185         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Obsolescent_Package_With_Warning"),
         Switch      => gnatwj,
         Restriction => Not_A_Restriction_Id),
      GNAT0186         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Obsolescent_Procedure_With_Warning"),
         Switch      => gnatwj,
         Restriction => Not_A_Restriction_Id),
      GNAT0187         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Obsolescent_Function_With_Warning"),
         Switch      => gnatwj,
         Restriction => Not_A_Restriction_Id),
      GNAT0188         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Obsolescent_Procedure_Call_Warning"),
         Switch      => gnatwj,
         Restriction => Not_A_Restriction_Id),
      GNAT0189         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Obsolescent_Function_Call_Warning"),
         Switch      => gnatwj,
         Restriction => Not_A_Restriction_Id),
      GNAT0190         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Obsolescent_Type_Reference_Warning"),
         Switch      => gnatwj,
         Restriction => Not_A_Restriction_Id),
      GNAT0191         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Obsolescent_Component_Reference_Warning"),
         Switch      => gnatwj,
         Restriction => Not_A_Restriction_Id),
      GNAT0192         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Obsolescent_Variable_Reference_Warning"),
         Switch      => gnatwj,
         Restriction => Not_A_Restriction_Id),
      GNAT0193         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Obsolescent_Constant_Reference_Warning"),
         Switch      => gnatwj,
         Restriction => Not_A_Restriction_Id),
      GNAT0194         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Obsolescent_Enumeration_Literal_Reference_Warning"),
         Switch      => gnatwj,
         Restriction => Not_A_Restriction_Id),
      GNAT0195         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Obsolescent_Entity_Reference_Warning"),
         Switch      => gnatwj,
         Restriction => Not_A_Restriction_Id),
      GNAT0196         =>
        (Status      => Active,
         Human_Id    => new String'("No_Others_In_Aggregate_Warning"),
         Switch      => gnatwr,
         Restriction => Not_A_Restriction_Id),
      GNAT0197         =>
        (Status      => Active,
         Human_Id    => new String'("Pack_Pragma_Ignored_Warning"),
         Switch      => gnatwr,
         Restriction => Not_A_Restriction_Id),
      GNAT0198         =>
        (Status      => Active,
         Human_Id    => new String'("Pack_Pragma_No_Effect_Warning"),
         Switch      => gnatwr,
         Restriction => Not_A_Restriction_Id),
      GNAT0199         =>
        (Status      => Active,
         Human_Id    => new String'("Redundant_Others_In_Aggregate_Warning"),
         Switch      => gnatwr,
         Restriction => Not_A_Restriction_Id),
      GNAT0200         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Redundant_Base_Type_Attribute_Sem_Attr_Warning"),
         Switch      => gnatwr,
         Restriction => Not_A_Restriction_Id),
      GNAT0201         =>
        (Status      => Active,
         Human_Id    => new String'("Redundant_Others_In_Case_Warning"),
         Switch      => gnatwr,
         Restriction => Not_A_Restriction_Id),
      GNAT0202         =>
        (Status      => Active,
         Human_Id    => new String'("Empty_Range_Choice_Warning"),
         Switch      => gnatwr,
         Restriction => Not_A_Restriction_Id),
      GNAT0203         =>
        (Status      => Active,
         Human_Id    => new String'("Unnecessary_With_Of_Self_Warning"),
         Switch      => gnatwr,
         Restriction => Not_A_Restriction_Id),
      GNAT0204         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Redundant_With_Clause_In_Body_Warning"),
         Switch      => gnatwr,
         Restriction => Not_A_Restriction_Id),
      GNAT0205         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Unnecessary_With_Of_Ancestor_Warning"),
         Switch      => gnatwr,
         Restriction => Not_A_Restriction_Id),
      GNAT0206         =>
        (Status      => Active,
         Human_Id    => new String'("Redundant_With_Clause_Warning"),
         Switch      => gnatwr,
         Restriction => Not_A_Restriction_Id),
      GNAT0207         =>
        (Status      => Active,
         Human_Id    => new String'("Exception_Never_Raised_Warning"),
         Switch      => gnatwr,
         Restriction => Not_A_Restriction_Id),
      GNAT0208         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Useless_Reraise_Handler_Warning"),
         Switch      => gnatwr,
         Restriction => Not_A_Restriction_Id),
      GNAT0209         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Redundant_Confirming_Component_Clause_Warning"),
         Switch      => gnatwr,
         Restriction => Not_A_Restriction_Id),
      GNAT0210         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Useless_Assignment_To_Self_Named_Warning"),
         Switch      => gnatwr,
         Restriction => Not_A_Restriction_Id),
      GNAT0211         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Useless_Assignment_To_Self_Warning"),
         Switch      => gnatwr,
         Restriction => Not_A_Restriction_Id),
      GNAT0212         =>
        (Status      => Active,
         Human_Id    => new String'("If_Statement_No_Effect_Warning"),
         Switch      => gnatwr,
         Restriction => Not_A_Restriction_Id),
      GNAT0213         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Non_Dispatching_Abstract_Subprogram_Warning"),
         Switch      => gnatwr,
         Restriction => Not_A_Restriction_Id),
      GNAT0214         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Redundant_Use_Clause_Previous_Warning"),
         Switch      => gnatwr,
         Restriction => Not_A_Restriction_Id),
      GNAT0215         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Redundant_Use_Clause_Self_Warning"),
         Switch      => gnatwr,
         Restriction => Not_A_Restriction_Id),
      GNAT0216         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Redundant_Use_Type_Clause_Previous_Warning"),
         Switch      => gnatwr,
         Restriction => Not_A_Restriction_Id),
      GNAT0217         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Redundant_Use_Type_Clause_Known_Warning"),
         Switch      => gnatwr,
         Restriction => Not_A_Restriction_Id),
      GNAT0218         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Redundant_Use_Type_Clause_Unknown_Warning"),
         Switch      => gnatwr,
         Restriction => Not_A_Restriction_Id),
      GNAT0219         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Redundant_Use_Type_Package_Clause_Warning"),
         Switch      => gnatwr,
         Restriction => Not_A_Restriction_Id),
      GNAT0220         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Redundant_Use_Type_Inside_Package_Warning"),
         Switch      => gnatwr,
         Restriction => Not_A_Restriction_Id),
      GNAT0221         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Redundant_Renaming_Warning"),
         Switch      => gnatwr,
         Restriction => Not_A_Restriction_Id),
      GNAT0222         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Obsolescent_Renaming_Feature_Warning"),
         Switch      => gnatwr,
         Restriction => Not_A_Restriction_Id),
      GNAT0223         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Redundant_Base_Type_Attribute_Sem_Ch8_Warning"),
         Switch      => gnatwr,
         Restriction => Not_A_Restriction_Id),
      GNAT0224         =>
        (Status      => Active,
         Human_Id    => new String'("Redundant_Slice_Warning"),
         Switch      => gnatwr,
         Restriction => Not_A_Restriction_Id),
      GNAT0225         =>
        (Status      => Active,
         Human_Id    => new String'("Duplicate_Pragma_Warning"),
         Switch      => gnatwr,
         Restriction => Not_A_Restriction_Id),
      GNAT0226         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Redundant_Pure_Function_Pragma_Warning"),
         Switch      => gnatwr,
         Restriction => Not_A_Restriction_Id),
      GNAT0227         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Aspect_Not_Enforced_Inlined_Warning"),
         Switch      => gnatwr,
         Restriction => Not_A_Restriction_Id),
      GNAT0228         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Pragma_Not_Enforced_Inlined_Warning"),
         Switch      => gnatwr,
         Restriction => Not_A_Restriction_Id),
      GNAT0229         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Duplicate_Pragma_For_Entity_Warning"),
         Switch      => gnatwr,
         Restriction => Not_A_Restriction_Id),
      GNAT0230         =>
        (Status      => Active,
         Human_Id    => new String'("Redundant_Double_Negation_Warning"),
         Switch      => gnatwr,
         Restriction => Not_A_Restriction_Id),
      GNAT0231         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Redundant_Conversion_Named_Type_Warning"),
         Switch      => gnatwr,
         Restriction => Not_A_Restriction_Id),
      GNAT0232         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Redundant_Conversion_Anonymous_Type_Warning"),
         Switch      => gnatwr,
         Restriction => Not_A_Restriction_Id),
      GNAT0233         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Abs_Of_Non_Negative_Warning"),
         Switch      => gnatwr,
         Restriction => Not_A_Restriction_Id),
      GNAT0234         =>
        (Status      => Active,
         Human_Id    => new String'("Expression_Always_True_Warning"),
         Switch      => gnatwr,
         Restriction => Not_A_Restriction_Id),
      GNAT0235         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Comparison_With_True_Redundant_Warning"),
         Switch      => gnatwr,
         Restriction => Not_A_Restriction_Id),
      GNAT0236         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Variable_Never_Read_Never_Assigned_Warning"),
         Switch      => gnatwu,
         Restriction => Not_A_Restriction_Id),
      GNAT0237         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Entities_Of_Package_Referenced_Warning"),
         Switch      => gnatwu,
         Restriction => Not_A_Restriction_Id),
      GNAT0238         =>
        (Status      => Active,
         Human_Id    => new String'("Unit_Not_Referenced_Warning"),
         Switch      => gnatwu,
         Restriction => Not_A_Restriction_Id),
      GNAT0239         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Entities_Of_Unit_Referenced_Warning"),
         Switch      => gnatwu,
         Restriction => Not_A_Restriction_Id),
      GNAT0240         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Entities_Of_Unit_Referenced_Renaming_Warning"),
         Switch      => gnatwu,
         Restriction => Not_A_Restriction_Id),
      GNAT0241         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Unit_Not_Referenced_In_Spec_Warning"),
         Switch      => gnatwu,
         Restriction => Not_A_Restriction_Id),
      GNAT0242         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Entities_Of_Unit_Referenced_In_Spec_Warning"),
         Switch      => gnatwu,
         Restriction => Not_A_Restriction_Id),
      GNAT0243         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Unit_Never_Instantiated_Warning"),
         Switch      => gnatwu,
         Restriction => Not_A_Restriction_Id),
      GNAT0244         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Unit_Not_Instantiated_In_Spec_Warning"),
         Switch      => gnatwu,
         Restriction => Not_A_Restriction_Id),
      GNAT0245         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Formal_Parameter_Read_Never_Assigned_Warning"),
         Switch      => gnatwu,
         Restriction => Not_A_Restriction_Id),
      GNAT0246         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Renamed_Variable_Not_Referenced_Warning"),
         Switch      => gnatwu,
         Restriction => Not_A_Restriction_Id),
      GNAT0247         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Variable_Not_Referenced_Warning"),
         Switch      => gnatwu,
         Restriction => Not_A_Restriction_Id),
      GNAT0248         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Renamed_Constant_Not_Referenced_Warning"),
         Switch      => gnatwu,
         Restriction => Not_A_Restriction_Id),
      GNAT0249         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Constant_Not_Referenced_Warning"),
         Switch      => gnatwu,
         Restriction => Not_A_Restriction_Id),
      GNAT0250         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Discriminant_Not_Referenced_Warning"),
         Switch      => gnatwu,
         Restriction => Not_A_Restriction_Id),
      GNAT0251         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Named_Number_Not_Referenced_Warning"),
         Switch      => gnatwu,
         Restriction => Not_A_Restriction_Id),
      GNAT0252         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Formal_Object_Not_Referenced_Warning"),
         Switch      => gnatwu,
         Restriction => Not_A_Restriction_Id),
      GNAT0253         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Literal_Not_Referenced_Warning"),
         Switch      => gnatwu,
         Restriction => Not_A_Restriction_Id),
      GNAT0254         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Function_Not_Referenced_Warning"),
         Switch      => gnatwu,
         Restriction => Not_A_Restriction_Id),
      GNAT0255         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Procedure_Not_Referenced_Warning"),
         Switch      => gnatwu,
         Restriction => Not_A_Restriction_Id),
      GNAT0256         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Package_Not_Referenced_Warning"),
         Switch      => gnatwu,
         Restriction => Not_A_Restriction_Id),
      GNAT0257         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Exception_Not_Referenced_Warning"),
         Switch      => gnatwu,
         Restriction => Not_A_Restriction_Id),
      GNAT0258         =>
        (Status      => Active,
         Human_Id    => new String'("Label_Not_Referenced_Warning"),
         Switch      => gnatwu,
         Restriction => Not_A_Restriction_Id),
      GNAT0259         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Generic_Procedure_Never_Instantiated_Warning"),
         Switch      => gnatwu,
         Restriction => Not_A_Restriction_Id),
      GNAT0260         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Generic_Function_Never_Instantiated_Warning"),
         Switch      => gnatwu,
         Restriction => Not_A_Restriction_Id),
      GNAT0261         =>
        (Status      => Active,
         Human_Id    => new String'("Type_Not_Referenced_Warning"),
         Switch      => gnatwu,
         Restriction => Not_A_Restriction_Id),
      GNAT0262         =>
        (Status      => Active,
         Human_Id    => new String'("Entity_Not_Referenced_Warning"),
         Switch      => gnatwu,
         Restriction => Not_A_Restriction_Id),
      GNAT0263         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Use_Clause_Package_No_Effect_Warning"),
         Switch      => gnatwu,
         Restriction => Not_A_Restriction_Id),
      GNAT0264         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Use_Clause_Type_No_Effect_Warning"),
         Switch      => gnatwu,
         Restriction => Not_A_Restriction_Id),
      GNAT0265         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Discriminated_Record_No_C_Equivalent_Warning"),
         Switch      => gnatwx,
         Restriction => Not_A_Restriction_Id),
      GNAT0266         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Discriminated_Record_No_Cpp_Equivalent_Warning"),
         Switch      => gnatwx,
         Restriction => Not_A_Restriction_Id),
      GNAT0267         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Formal_Type_Not_C_Pointer_Warning"),
         Switch      => gnatwx,
         Restriction => Not_A_Restriction_Id),
      GNAT0268         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Formal_8bit_Ada_Boolean_Warning"),
         Switch      => gnatwx,
         Restriction => Not_A_Restriction_Id),
      GNAT0269         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Formal_Tagged_Type_No_C_Equivalent_Warning"),
         Switch      => gnatwx,
         Restriction => Not_A_Restriction_Id),
      GNAT0270         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Subprogram_Pointer_Wrong_Convention_Warning"),
         Switch      => gnatwx,
         Restriction => Not_A_Restriction_Id),
      GNAT0271         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Argument_Unconstrained_Array_Warning"),
         Switch      => gnatwx,
         Restriction => Not_A_Restriction_Id),
      GNAT0272         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Return_Type_Not_C_Pointer_Warning"),
         Switch      => gnatwx,
         Restriction => Not_A_Restriction_Id),
      GNAT0273         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Return_Type_8bit_Ada_Boolean_Warning"),
         Switch      => gnatwx,
         Restriction => Not_A_Restriction_Id),
      GNAT0274         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Return_Type_Not_C_Type_Warning"),
         Switch      => gnatwx,
         Restriction => Not_A_Restriction_Id),
      GNAT0275         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Return_Type_Wrong_Convention_Subprogram_Warning"),
         Switch      => gnatwx,
         Restriction => Not_A_Restriction_Id),
      GNAT0276         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Foreign_Function_Returns_Unconstrained_Array_Warning"),
         Switch      => gnatwx,
         Restriction => Not_A_Restriction_Id),
      GNAT0277         =>
        (Status      => Active,
         Human_Id    =>
           new String'(
             "Foreign_Function_Returns_Unconstrained_Array_Body_Warning"),
         Switch      => gnatwx,
         Restriction => Not_A_Restriction_Id),
      GNAT0278         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Parameter_Default_In_Non_Ada_Call_Warning"),
         Switch      => gnatwx,
         Restriction => Not_A_Restriction_Id),
      GNAT0279         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Access_Type_Not_C_Pointer_Warning"),
         Switch      => gnatwx,
         Restriction => Not_A_Restriction_Id),
      GNAT0280         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Export_Makes_Variable_Static_Warning"),
         Switch      => gnatwx,
         Restriction => Not_A_Restriction_Id),
      GNAT0281         =>
        (Status      => Active,
         Human_Id    =>
           new String'("All_Instances_Same_External_Name_Warning"),
         Switch      => gnatwx,
         Restriction => Not_A_Restriction_Id),
      GNAT0282         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Import_Object_Has_Defaults_Warning"),
         Switch      => gnatwx,
         Restriction => Not_A_Restriction_Id),
      GNAT0283         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Range_Test_Optimized_Out_Of_Range_Warning"),
         Switch      => gnatwc,
         Restriction => Not_A_Restriction_Id),
      GNAT0284         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Range_Test_Optimized_In_Range_Warning"),
         Switch      => gnatwc,
         Restriction => Not_A_Restriction_Id),
      GNAT0285         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Value_In_Range_Only_If_Invalid_Warning"),
         Switch      => gnatwc,
         Restriction => Not_A_Restriction_Id),
      GNAT0286         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Value_Out_Of_Range_Only_If_Invalid_Warning"),
         Switch      => gnatwc,
         Restriction => Not_A_Restriction_Id),
      GNAT0287         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Could_Replace_Le_By_Eq_Warning"),
         Switch      => gnatwc,
         Restriction => Not_A_Restriction_Id),
      GNAT0288         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Can_Never_Be_Greater_Replace_By_Eq_Warning"),
         Switch      => gnatwc,
         Restriction => Not_A_Restriction_Id),
      GNAT0289         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Can_Never_Be_Less_Replace_By_Eq_Warning"),
         Switch      => gnatwc,
         Restriction => Not_A_Restriction_Id),
      GNAT0290         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Condition_Only_False_If_Invalid_Warning"),
         Switch      => gnatwc,
         Restriction => Not_A_Restriction_Id),
      GNAT0291         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Condition_Only_True_If_Invalid_Warning"),
         Switch      => gnatwc,
         Restriction => Not_A_Restriction_Id),
      GNAT0292         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Condition_Always_True_Warning"),
         Switch      => gnatwc,
         Restriction => Not_A_Restriction_Id),
      GNAT0293         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Condition_Always_False_Warning"),
         Switch      => gnatwc,
         Restriction => Not_A_Restriction_Id),
      GNAT0294         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Entity_Only_In_Ada_2005_Warning"),
         Switch      => gnatwy,
         Restriction => Not_A_Restriction_Id),
      GNAT0295         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Entity_Only_In_Ada_2012_Warning"),
         Switch      => gnatwy,
         Restriction => Not_A_Restriction_Id),
      GNAT0296         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Entity_Only_In_Ada_2022_Warning"),
         Switch      => gnatwy,
         Restriction => Not_A_Restriction_Id),
      GNAT0297         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Subprogram_Only_In_Ada_2022_Warning"),
         Switch      => gnatwy,
         Restriction => Not_A_Restriction_Id),
      GNAT0298         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Reserved_Word_Ada_2005_Warning"),
         Switch      => gnatwy,
         Restriction => Not_A_Restriction_Id),
      GNAT0299         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Reserved_Word_Ada_2012_Warning"),
         Switch      => gnatwy,
         Restriction => Not_A_Restriction_Id),
      GNAT0300         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Access_Subtype_Not_Allowed_Ada_2005_Warning"),
         Switch      => gnatwy,
         Restriction => Not_A_Restriction_Id),
      GNAT0301         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Generic_Body_Access_Subtype_Ada_2005_Warning"),
         Switch      => gnatwy,
         Restriction => Not_A_Restriction_Id),
      GNAT0302         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Null_Not_Allowed_Ada_2012_Warning"),
         Switch      => gnatwy,
         Restriction => Not_A_Restriction_Id),
      GNAT0303         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Limited_Return_In_Generic_Ada_2005_Warning"),
         Switch      => gnatwy,
         Restriction => Not_A_Restriction_Id),
      GNAT0304         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Return_By_Reference_Ada_2005_Warning"),
         Switch      => gnatwy,
         Restriction => Not_A_Restriction_Id),
      GNAT0305         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Copy_Limited_Object_Ada_2005_Warning"),
         Switch      => gnatwy,
         Restriction => Not_A_Restriction_Id),
      GNAT0306         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Type_Frozen_Equality_Ada_2012_Warning"),
         Switch      => gnatwy,
         Restriction => Not_A_Restriction_Id),
      GNAT0307         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Equality_Declared_After_Freeze_Ada_2012_Warning"),
         Switch      => gnatwy,
         Restriction => Not_A_Restriction_Id),
      GNAT0308         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Aliased_Return_Not_Limited_Ada_2012_Warning"),
         Switch      => gnatwy,
         Restriction => Not_A_Restriction_Id),
      GNAT0309         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Unchecked_Conversion_Nonportable_Representation"),
         Switch      => gnatwz,
         Restriction => Not_A_Restriction_Id),
      GNAT0310         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Unchecked_Conversion_Different_Conventions_Warning"),
         Switch      => gnatwz,
         Restriction => Not_A_Restriction_Id),
      GNAT0311         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Unchecked_Conversion_Different_Sizes_Warning"),
         Switch      => gnatwz,
         Restriction => Not_A_Restriction_Id),
      GNAT0312         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Unchecked_Conversion_Stricter_Alignment_Warning"),
         Switch      => gnatwz,
         Restriction => Not_A_Restriction_Id),
      GNAT0313         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Instantiation_May_Raise_Program_Error_Warning"),
         Switch      => gnatwl,
         Restriction => Not_A_Restriction_Id),
      GNAT0314         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Implicit_Call_May_Raise_Program_Error_Warning"),
         Switch      => gnatwl,
         Restriction => Not_A_Restriction_Id),
      GNAT0315         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Call_May_Raise_Program_Error_Warning"),
         Switch      => gnatwl,
         Restriction => Not_A_Restriction_Id),
      GNAT0316         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Late_Primitive_After_Private_Extension_Warning"),
         Switch      => gnatw_dot_j,
         Restriction => Not_A_Restriction_Id),
      GNAT0317         =>
        (Status      => Active,
         Human_Id    =>
           new String'(
             "Inherits_First_Controlling_Parameter_Interface_Warning"),
         Switch      => gnatw_underscore_j,
         Restriction => Not_A_Restriction_Id),
      GNAT0318         =>
        (Status      => Active,
         Human_Id    =>
           new String'(
             "Inherits_First_Controlling_Parameter_Iface_Warning"),
         Switch      => gnatw_underscore_j,
         Restriction => Not_A_Restriction_Id),
      GNAT0319         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Not_Dispatching_Primitive_Warning"),
         Switch      => gnatw_underscore_j,
         Restriction => Not_A_Restriction_Id),
      GNAT0320         =>
        (Status      => Active,
         Human_Id    =>
           new String'("First_Controlling_Parameter_No_Effect_Warning"),
         Switch      => gnatw_underscore_j,
         Restriction => Not_A_Restriction_Id),
      GNAT0321         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Internal_GNAT_Unit_Warning"),
         Switch      => gnatwi,
         Restriction => Not_A_Restriction_Id),
      GNAT0322         =>
        (Status      => Active,
         Human_Id    => new String'("Ada_2005_Unit_Warning"),
         Switch      => gnatwi,
         Restriction => Not_A_Restriction_Id),
      GNAT0323         =>
        (Status      => Active,
         Human_Id    => new String'("Ada_2012_Unit_Warning"),
         Switch      => gnatwi,
         Restriction => Not_A_Restriction_Id),
      GNAT0324         =>
        (Status      => Active,
         Human_Id    => new String'("Ada_2022_Unit_Warning"),
         Switch      => gnatwi,
         Restriction => Not_A_Restriction_Id),
      GNAT0325         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Implicit_Dereference_Prefix_Warning"),
         Switch      => gnatwd,
         Restriction => Not_A_Restriction_Id),
      GNAT0326         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Implicit_Dereference_Actual_Warning"),
         Switch      => gnatwd,
         Restriction => Not_A_Restriction_Id),
      GNAT0327         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Implicit_Dereference_Name_Warning"),
         Switch      => gnatwd,
         Restriction => Not_A_Restriction_Id),
      GNAT0328         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Implicit_Dereference_Prefix2_Warning"),
         Switch      => gnatwd,
         Restriction => Not_A_Restriction_Id),
      GNAT0329         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Size_Not_Multiple_Of_Alignment_Size_First_Warning"),
         Switch      => gnatw_dot_z,
         Restriction => Not_A_Restriction_Id),
      GNAT0330         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Size_Not_Multiple_Of_Alignment_Align_First_Warning"),
         Switch      => gnatw_dot_z,
         Restriction => Not_A_Restriction_Id),
      GNAT0331         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Assertion_Will_Fail_Warning"),
         Switch      => gnatw_dot_a,
         Restriction => Not_A_Restriction_Id),
      GNAT0332         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Check_Will_Fail_Warning"),
         Switch      => gnatw_dot_a,
         Restriction => Not_A_Restriction_Id),
      GNAT0333         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Suspicious_Loop_Variable_Unused_Warning"),
         Switch      => gnatw_dot_t,
         Restriction => Not_A_Restriction_Id),
      GNAT0334         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Suspicious_Loop_Variable_Expression_Warning"),
         Switch      => gnatw_dot_t,
         Restriction => Not_A_Restriction_Id),
      GNAT0335         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Package_Requires_Body_Elaborate_Body_Warning"),
         Switch      => gnatw_dot_y,
         Restriction => Not_A_Restriction_Id),
      GNAT0336         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Package_Requires_Body_Subprogram_Warning"),
         Switch      => gnatw_dot_y,
         Restriction => Not_A_Restriction_Id),
      GNAT0337         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Declaration_Hides_One_Warning"),
         Switch      => gnatwh,
         Restriction => Not_A_Restriction_Id),
      GNAT0338         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Declaration_Hides_Warning"),
         Switch      => gnatwh,
         Restriction => Not_A_Restriction_Id),
      GNAT0339         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Equality_Should_Be_Parenthesized_Warning"),
         Switch      => gnatwq,
         Restriction => Not_A_Restriction_Id),
      GNAT0340         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Not_Should_Be_Parenthesized_Warning"),
         Switch      => gnatwq,
         Restriction => Not_A_Restriction_Id),
      GNAT0341         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Predefined_Equality_Used_Warning"),
         Switch      => gnatw_underscore_q,
         Restriction => Not_A_Restriction_Id),
      GNAT0342         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Unable_To_Inline_Subprograms_Warning"),
         Switch      => gnatwp,
         Restriction => Not_A_Restriction_Id),
      GNAT0343         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Unrecognized_Pragma_Warning"),
         Switch      => gnatwg,
         Restriction => Not_A_Restriction_Id),
      GNAT0344         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Constant_Overlays_Variable_Warning"),
         Switch      => gnatwo,
         Restriction => Not_A_Restriction_Id),
      GNAT0345         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Aggregate_Not_Fully_Initialized_Warning"),
         Switch      => gnatwv,
         Restriction => Not_A_Restriction_Id),
      GNAT0346         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Anonymous_Access_Allocator_Warning"),
         Switch      => gnatw_underscore_a,
         Restriction => Not_A_Restriction_Id),
      GNAT0347         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Condition_Not_Known_At_Compile_Time_Warning"),
         Switch      => gnatw_underscore_c,
         Restriction => Not_A_Restriction_Id),
      GNAT0348         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Memory_Layout_Out_Of_Order_Warning"),
         Switch      => gnatw_underscore_r,
         Restriction => Not_A_Restriction_Id),
      GNAT0349         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Standard_Entity_Redefinition_Warning"),
         Switch      => gnatw_dot_k,
         Restriction => Not_A_Restriction_Id),
      GNAT0350         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Inherits_Predicate_Warning"),
         Switch      => gnatw_dot_l,
         Restriction => Not_A_Restriction_Id),
      GNAT0351         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Implicit_Dereference_Array_Prefix_Warning"),
         Switch      => gnatwd,
         Restriction => Not_A_Restriction_Id),
      GNAT0352         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Implicit_Dereference_Attr_Prefix_Warning"),
         Switch      => gnatwd,
         Restriction => Not_A_Restriction_Id),
      GNAT0353         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Implicit_Dereference_Slice_Warning"),
         Switch      => gnatwd,
         Restriction => Not_A_Restriction_Id),
      GNAT0354         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Formal_Parameter_Read_Never_Assigned_V_Warning"),
         Switch      => gnatwv,
         Restriction => Not_A_Restriction_Id),
      GNAT0355         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Variable_Read_Never_Assigned_Warning"),
         Switch      => gnatwv,
         Restriction => Not_A_Restriction_Id),
      GNAT0356         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Out_Parameter_Not_Set_Before_Return_Warning"),
         Switch      => gnatwv,
         Restriction => Not_A_Restriction_Id),
      GNAT0357         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Generic_Uninitialized_Formal_Private_Warning"),
         Switch      => gnatwv,
         Restriction => Not_A_Restriction_Id),
      GNAT0358         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Actual_Should_Be_Initialized_Warning"),
         Switch      => gnatwv,
         Restriction => Not_A_Restriction_Id),
      GNAT0359         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Formal_Parameter_Not_Referenced_Short_Warning"),
         Switch      => gnatwf,
         Restriction => Not_A_Restriction_Id),
      GNAT0360         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Formal_Parameter_Not_Referenced_Warning"),
         Switch      => gnatwf,
         Restriction => Not_A_Restriction_Id),
      GNAT0361         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Fixed_Point_Not_Multiple_Of_Small_Warning"),
         Switch      => gnatwb,
         Restriction => Not_A_Restriction_Id),
      GNAT0362         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Code_Never_Executed_Deleted_Warning"),
         Switch      => gnatwt,
         Restriction => Not_A_Restriction_Id),
      GNAT0363         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Index_May_Assume_Lower_Bound_Warning"),
         Switch      => gnatww,
         Restriction => Not_A_Restriction_Id),
      GNAT0364         =>
        (Status      => Active,
         Human_Id    =>
           new String'("String_Index_Should_Be_Positive_Warning"),
         Switch      => gnatww,
         Restriction => Not_A_Restriction_Id),
      GNAT0365         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Index_Out_Of_Allowed_Range_Warning"),
         Switch      => gnatww,
         Restriction => Not_A_Restriction_Id),
      GNAT0366         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Variable_Assigned_Never_Read_Warning"),
         Switch      => gnatwm,
         Restriction => Not_A_Restriction_Id),
      GNAT0367         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Possibly_Useless_Assignment_Warning"),
         Switch      => gnatwm,
         Restriction => Not_A_Restriction_Id),
      GNAT0368         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Call_Modified_Value_Overwritten_Warning"),
         Switch      => gnatw_dot_o,
         Restriction => Not_A_Restriction_Id),
      GNAT0369         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Useless_Assignment_Value_Overwritten_Warning"),
         Switch      => gnatwm,
         Restriction => Not_A_Restriction_Id),
      GNAT0370         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Component_Clause_Warning"),
         Switch      => gnatw_dot_c,
         Restriction => Not_A_Restriction_Id),
      GNAT0371         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Access_Attribute_Before_Body_Warning"),
         Switch      => gnatw_dot_f,
         Restriction => Not_A_Restriction_Id),
      GNAT0372         =>
        (Status      => Active,
         Human_Id    => new String'("Record_Gap_Warning"),
         Switch      => gnatw_dot_h,
         Restriction => Not_A_Restriction_Id),
      GNAT0373         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Atomic_Synchronization_Set_Entity_Warning"),
         Switch      => gnatw_dot_n,
         Restriction => Not_A_Restriction_Id),
      GNAT0374         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Atomic_Synchronization_Set_Warning"),
         Switch      => gnatw_dot_n,
         Restriction => Not_A_Restriction_Id),
      GNAT0375         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Call_Modified_Value_Not_Referenced_Warning"),
         Switch      => gnatw_dot_o,
         Restriction => Not_A_Restriction_Id),
      GNAT0376         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Actuals_May_Be_Wrong_Order_Warning"),
         Switch      => gnatw_dot_p,
         Restriction => Not_A_Restriction_Id),
      GNAT0377         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Renaming_Function_Result_Suspicious_Warning"),
         Switch      => gnatw_dot_r,
         Restriction => Not_A_Restriction_Id),
      GNAT0378         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Component_Size_Overrides_Size_Clause_Warning"),
         Switch      => gnatw_dot_s,
         Restriction => Not_A_Restriction_Id),
      GNAT0379         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Component_Size_Overrides_Size_Clause2_Warning"),
         Switch      => gnatw_dot_s,
         Restriction => Not_A_Restriction_Id),
      GNAT0380         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Limited_Component_Makes_Type_Limited_Warning"),
         Switch      => gnatw_underscore_l,
         Restriction => Not_A_Restriction_Id),
      GNAT0381         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Result_Subtypes_Different_Declarations_Warning"),
         Switch      => gnatw_underscore_p,
         Restriction => Not_A_Restriction_Id),
      GNAT0382         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Formal_Subtypes_Different_Declarations_Warning"),
         Switch      => gnatw_underscore_p,
         Restriction => Not_A_Restriction_Id),
      GNAT0383         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Ineffective_Predicate_Test_Range_Warning"),
         Switch      => gnatw_underscore_s,
         Restriction => Not_A_Restriction_Id),
      GNAT0384         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Ineffective_Predicate_Test_Enum_Warning"),
         Switch      => gnatw_underscore_s,
         Restriction => Not_A_Restriction_Id),
      GNAT0385         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Ineffective_Predicate_Test_Value_Warning"),
         Switch      => gnatw_underscore_s,
         Restriction => Not_A_Restriction_Id),
      GNAT0386         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Power_Of_Two_Modulus_May_Be_Intended_Warning"),
         Switch      => gnatw_dot_m,
         Restriction => Not_A_Restriction_Id),
      GNAT0387         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Suspicious_Mod_Value_Ch3_Warning"),
         Switch      => gnatw_dot_m,
         Restriction => Not_A_Restriction_Id),
      GNAT0388         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Suspicious_Mod_Value_Ch4_Warning"),
         Switch      => gnatw_dot_m,
         Restriction => Not_A_Restriction_Id),
      GNAT0389         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Negative_Modular_Literal_Warning"),
         Switch      => gnatw_dot_m,
         Restriction => Not_A_Restriction_Id),
      GNAT0390         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Unordered_Enum_Comparison_Attr_Warning"),
         Switch      => gnatw_dot_u,
         Restriction => Not_A_Restriction_Id),
      GNAT0391         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Unordered_Enum_Comparison_Res_Warning"),
         Switch      => gnatw_dot_u,
         Restriction => Not_A_Restriction_Id),
      GNAT0392         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Unordered_Enum_Subrange_Warning"),
         Switch      => gnatw_dot_u,
         Restriction => Not_A_Restriction_Id),
      GNAT0393         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Multibyte_Nonstandard_Bit_Order_CC_Warning"),
         Switch      => gnatw_dot_v,
         Restriction => Not_A_Restriction_Id),
      GNAT0394         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Reverse_Bit_Order_Machine_Scalar_Warning"),
         Switch      => gnatw_dot_v,
         Restriction => Not_A_Restriction_Id),
      GNAT0395         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Multibyte_Nonstandard_Bit_Order_CLC_Warning"),
         Switch      => gnatw_dot_v,
         Restriction => Not_A_Restriction_Id),
      GNAT0396         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Bit_Order_Does_Not_Affect_Byte_Order_Warning"),
         Switch      => gnatw_dot_v,
         Restriction => Not_A_Restriction_Id),
      GNAT0397         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Position_Normalized_Before_Bit_Order_Warning"),
         Switch      => gnatw_dot_v,
         Restriction => Not_A_Restriction_Id),
      GNAT0398         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Warnings_Off_No_Matching_On_Warning"),
         Switch      => gnatw_dot_w,
         Restriction => Not_A_Restriction_Id),
      GNAT0399         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Warnings_Off_No_Warning_Suppressed_Warning"),
         Switch      => gnatw_dot_w,
         Restriction => Not_A_Restriction_Id),
      GNAT0400         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Warnings_Off_Use_Unmodified_Warning"),
         Switch      => gnatw_dot_w,
         Restriction => Not_A_Restriction_Id),
      GNAT0401         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Warnings_Off_Use_Unreferenced_Warning"),
         Switch      => gnatw_dot_w,
         Restriction => Not_A_Restriction_Id),
      GNAT0402         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Warnings_Off_Pragma_Unused_Warning"),
         Switch      => gnatw_dot_w,
         Restriction => Not_A_Restriction_Id),
      GNAT0403         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Propagation_May_Call_LCH_Warning"),
         Switch      => gnatw_dot_x,
         Restriction => Not_A_Restriction_Id),
      GNAT0404         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Propagation_May_Raise_Unhandled_Warning"),
         Switch      => gnatw_dot_x,
         Restriction => Not_A_Restriction_Id),
      GNAT0405         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Propagation_Handler_Never_Entered_Warning"),
         Switch      => gnatw_dot_x,
         Restriction => Not_A_Restriction_Id),
      GNAT0406         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Propagation_LCH_Called_On_Exception_Warning"),
         Switch      => gnatw_dot_x,
         Restriction => Not_A_Restriction_Id),
      GNAT0407         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Propagation_Execution_May_Raise_Warning"),
         Switch      => gnatw_dot_x,
         Restriction => Not_A_Restriction_Id),
      GNAT0408         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Component_Size_Clause_Biased_Warning"),
         Switch      => gnatw_dot_b,
         Restriction => Not_A_Restriction_Id),
      GNAT0409         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Attribute_Clause_Biased_Warning"),
         Switch      => gnatw_dot_b,
         Restriction => Not_A_Restriction_Id),
      GNAT0410         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Size_Clause_Enum_Biased_Warning"),
         Switch      => gnatw_dot_b,
         Restriction => Not_A_Restriction_Id),
      GNAT0411         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Component_Clause_Biased_Warning"),
         Switch      => gnatw_dot_b,
         Restriction => Not_A_Restriction_Id),
      GNAT0412         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Elab_Instantiation_During_Elaboration_Info"),
         Switch      => gnatel,
         Restriction => Not_A_Restriction_Id),
      GNAT0413         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Elab_Access_During_Elaboration_Info"),
         Switch      => gnatel,
         Restriction => Not_A_Restriction_Id),
      GNAT0414         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Elab_Implicit_Call_During_Elaboration_Info"),
         Switch      => gnatel,
         Restriction => Not_A_Restriction_Id),
      GNAT0415         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Elab_Call_During_Elaboration_Info"),
         Switch      => gnatel,
         Restriction => Not_A_Restriction_Id),
      GNAT0416         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Elab_Attr_Access_During_Elaboration_Info"),
         Switch      => gnatel,
         Restriction => Not_A_Restriction_Id),
      GNAT0417         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Elab_Task_Activation_During_Elaboration_Info"),
         Switch      => gnatel,
         Restriction => Not_A_Restriction_Id),
      GNAT0418         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Elab_Missing_Pragma_For_Unit_Info"),
         Switch      => gnatel,
         Restriction => Not_A_Restriction_Id),
      GNAT0419         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Elab_Implicit_Pragma_Generated_For_Unit_Info"),
         Switch      => gnatel,
         Restriction => Not_A_Restriction_Id),
      GNAT0420         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Elab_Call_Requires_Elaborate_All_Info"),
         Switch      => gnatel,
         Restriction => Not_A_Restriction_Id),
      GNAT0421         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Elab_Task_Activation_Requires_Elaborate_All_Info"),
         Switch      => gnatel,
         Restriction => Not_A_Restriction_Id),
      GNAT0422         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Writable_Actual_Overlaps_Actual_Warning"),
         Switch      => gnatw_dot_i,
         Restriction => Not_A_Restriction_Id),
      GNAT0423         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Constant_May_Be_Modified_Address_Clause_Warning"),
         Switch      => gnatwo,
         Restriction => Not_A_Restriction_Id),
      GNAT0424         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Default_Init_May_Modify_Overlaid_Entity_Warning"),
         Switch      => gnatwo,
         Restriction => Not_A_Restriction_Id),
      GNAT0425         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Default_Init_May_Modify_Overlaid_Storage_Warning"),
         Switch      => gnatwo,
         Restriction => Not_A_Restriction_Id),
      GNAT0426         =>
        (Status      => Active,
         Human_Id    =>
           new String'(
             "Constant_Modified_Via_Address_Clause_Util_Warning"),
         Switch      => gnatwo,
         Restriction => Not_A_Restriction_Id),
      GNAT0427         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Inherits_Pre_Class_Aspect_Info"),
         Switch      => gnatw_dot_l,
         Restriction => Not_A_Restriction_Id),
      GNAT0428         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Inherits_Post_Class_Aspect_Info"),
         Switch      => gnatw_dot_l,
         Restriction => Not_A_Restriction_Id),
      GNAT0429         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Inherits_Invariant_Class_Aspect_Info"),
         Switch      => gnatw_dot_l,
         Restriction => Not_A_Restriction_Id),
      GNAT0430         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Useless_Postcondition_No_Return_Warning"),
         Switch      => gnatw_dot_t,
         Restriction => Not_A_Restriction_Id),
      GNAT0431         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Unused_Variable_In_Quantified_Expr_Warning"),
         Switch      => gnatw_dot_t,
         Restriction => Not_A_Restriction_Id),
      GNAT0432         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Contract_Case_No_Outcome_Check_Warning"),
         Switch      => gnatw_dot_t,
         Restriction => Not_A_Restriction_Id),
      GNAT0433         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Refined_Postcondition_No_Outcome_Check_Warning"),
         Switch      => gnatw_dot_t,
         Restriction => Not_A_Restriction_Id),
      GNAT0434         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Postcondition_No_Outcome_Check_Warning"),
         Switch      => gnatw_dot_t,
         Restriction => Not_A_Restriction_Id),
      GNAT0435         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Contract_Mentions_Function_Result_Warning"),
         Switch      => gnatw_dot_t,
         Restriction => Not_A_Restriction_Id),
      GNAT0436         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Contract_Cases_No_Result_Warning"),
         Switch      => gnatw_dot_t,
         Restriction => Not_A_Restriction_Id),
      GNAT0437         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Postcondition_No_Result_Warning"),
         Switch      => gnatw_dot_t,
         Restriction => Not_A_Restriction_Id),
      GNAT0438         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Suspicious_Equality_Modified_Object_Warning"),
         Switch      => gnatw_dot_t,
         Restriction => Not_A_Restriction_Id),
      GNAT0439         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Suspicious_Inequality_Modified_Object_Warning"),
         Switch      => gnatw_dot_t,
         Restriction => Not_A_Restriction_Id),
      GNAT0440         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Declaration_Hides_Predefined_Operator_Warning"),
         Switch      => gnatwh,
         Restriction => Not_A_Restriction_Id),
      GNAT0441         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Visible_Declaration_Hides_Use_Clause_Warning"),
         Switch      => gnatwh,
         Restriction => Not_A_Restriction_Id),
      GNAT0442         =>
        (Status      => Active,
         Human_Id    =>
           new String'("For_Loop_Implicitly_Declares_Variable_Warning"),
         Switch      => gnatwh,
         Restriction => Not_A_Restriction_Id),
      GNAT0443         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Component_Clause_Out_Of_Order_Warning"),
         Switch      => gnatw_underscore_r,
         Restriction => Not_A_Restriction_Id),
      GNAT0444         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Package_Requires_Body_Generic_Parent_Elab_Body_Info"),
         Switch      => gnatw_dot_y,
         Restriction => Not_A_Restriction_Id),
      GNAT0445         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Package_Requires_Body_Abstract_State_Info"),
         Switch      => gnatw_dot_y,
         Restriction => Not_A_Restriction_Id),
      GNAT0446         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Package_Requires_Body_Completion_Info"),
         Switch      => gnatw_dot_y,
         Restriction => Not_A_Restriction_Id),
      GNAT0447         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Assertion_Would_Fail_Warning"),
         Switch      => gnatw_dot_a,
         Restriction => Not_A_Restriction_Id),
      GNAT0448         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Check_Would_Fail_Warning"),
         Switch      => gnatw_dot_a,
         Restriction => Not_A_Restriction_Id),
      GNAT0449         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Entity_Is_Always_True_Warning"),
         Switch      => gnatwr,
         Restriction => Not_A_Restriction_Id),
      GNAT0450         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Suspicious_Index_Replace_With_First_Warning"),
         Switch      => gnatww,
         Restriction => Not_A_Restriction_Id),
      GNAT0451         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Suspicious_Index_Replace_With_First_Plus_Warning"),
         Switch      => gnatww,
         Restriction => Not_A_Restriction_Id),
      GNAT0452         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Suspicious_Index_Replace_Complex_Warning"),
         Switch      => gnatww,
         Restriction => Not_A_Restriction_Id),
      GNAT0453         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Suspicious_Index_Replace_Length_With_Last_Warning"),
         Switch      => gnatww,
         Restriction => Not_A_Restriction_Id),
      GNAT0454         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Suspicious_Index_Replace_Length_Minus_Warning"),
         Switch      => gnatww,
         Restriction => Not_A_Restriction_Id),
      GNAT0455         =>
        (Status      => Active,
         Human_Id    =>
           new String'(
             "Multibyte_Nonstandard_Bit_Order_Little_Endian_Warning"),
         Switch      => gnatw_dot_v,
         Restriction => Not_A_Restriction_Id),
      GNAT0456         =>
        (Status      => Active,
         Human_Id    =>
           new String'(
             "Multibyte_Nonstandard_Bit_Order_CLC_Little_Endian_Warning"),
         Switch      => gnatw_dot_v,
         Restriction => Not_A_Restriction_Id),
      GNAT0457         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Instantiation_Before_Body_Seen_Warning"),
         Switch      => No_Switch_Id,
         Restriction => Not_A_Restriction_Id),
      GNAT0458         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Call_Before_Body_Seen_Warning"),
         Switch      => No_Switch_Id,
         Restriction => Not_A_Restriction_Id),

      --  gnatel elaboration info diagnostics

      GNAT0459         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Assignment_During_Elaboration_Info"),
         Switch      => gnatel,
         Restriction => Not_A_Restriction_Id),
      GNAT0460         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Read_Variable_During_Elaboration_Check_Info"),
         Switch      => gnatel,
         Restriction => Not_A_Restriction_Id),
      GNAT0461         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Accept_Entry_During_Elaboration_Info"),
         Switch      => gnatel,
         Restriction => Not_A_Restriction_Id),
      GNAT0462         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Call_During_Elaboration_Info"),
         Switch      => gnatel,
         Restriction => Not_A_Restriction_Id),
      GNAT0463         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Type_Actions_During_Elaboration_Info"),
         Switch      => gnatel,
         Restriction => Not_A_Restriction_Id),
      GNAT0464         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Verification_During_Elaboration_Info"),
         Switch      => gnatel,
         Restriction => Not_A_Restriction_Id),
      GNAT0465         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Instantiation_During_Elaboration_Info"),
         Switch      => gnatel,
         Restriction => Not_A_Restriction_Id),
      GNAT0466         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Variable_Reference_During_Elaboration_Info"),
         Switch      => gnatel,
         Restriction => Not_A_Restriction_Id),
      GNAT0467         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Cannot_Inline_Unconstrained_Return_Warning"),
         Switch      => gnatwp,
         Restriction => Not_A_Restriction_Id),
      GNAT0468         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Cannot_Inline_Controlled_Return_Warning"),
         Switch      => gnatwp,
         Restriction => Not_A_Restriction_Id),
      GNAT0469         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Cannot_Inline_Ghost_Function_Warning"),
         Switch      => gnatwp,
         Restriction => Not_A_Restriction_Id),
      GNAT0470         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Cannot_Inline_Exception_Handler_Warning"),
         Switch      => gnatwp,
         Restriction => Not_A_Restriction_Id),
      GNAT0471         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Cannot_Inline_Body_Too_Large_Warning"),
         Switch      => gnatwp,
         Restriction => Not_A_Restriction_Id),
      GNAT0472         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Cannot_Inline_Forward_Instance_Warning"),
         Switch      => gnatwp,
         Restriction => Not_A_Restriction_Id),
      GNAT0473         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Cannot_Inline_Unconstrained_Return2_Warning"),
         Switch      => gnatwp,
         Restriction => Not_A_Restriction_Id),
      GNAT0474         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Cannot_Inline_Object_Renaming_Warning"),
         Switch      => gnatwp,
         Restriction => Not_A_Restriction_Id),
      GNAT0475         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Cannot_Inline_Recursive_Warning"),
         Switch      => gnatwp,
         Restriction => Not_A_Restriction_Id),
      GNAT0476         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Cannot_Inline_Nested_Package_Decl_Warning"),
         Switch      => gnatwp,
         Restriction => Not_A_Restriction_Id),
      GNAT0477         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Cannot_Inline_Nested_Package_Inst_Warning"),
         Switch      => gnatwp,
         Restriction => Not_A_Restriction_Id),
      GNAT0478         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Cannot_Inline_Nested_Task_Warning"),
         Switch      => gnatwp,
         Restriction => Not_A_Restriction_Id),
      GNAT0479         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Cannot_Inline_Nested_Protected_Warning"),
         Switch      => gnatwp,
         Restriction => Not_A_Restriction_Id),
      GNAT0480         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Cannot_Inline_Nested_Subprogram_Warning"),
         Switch      => gnatwp,
         Restriction => Not_A_Restriction_Id),
      GNAT0481         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Cannot_Inline_Nested_Function_Inst_Warning"),
         Switch      => gnatwp,
         Restriction => Not_A_Restriction_Id),
      GNAT0482         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Cannot_Inline_Nested_Procedure_Inst_Warning"),
         Switch      => gnatwp,
         Restriction => Not_A_Restriction_Id),
      GNAT0483         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Cannot_Inline_Subtype_With_Predicate_Warning"),
         Switch      => gnatwp,
         Restriction => Not_A_Restriction_Id),
      GNAT0484         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Cannot_Inline_Non_Allowed_Statement_Warning"),
         Switch      => gnatwp,
         Restriction => Not_A_Restriction_Id),
      GNAT0485         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Cannot_Inline_Exception_Handler2_Warning"),
         Switch      => gnatwp,
         Restriction => Not_A_Restriction_Id),
      GNAT0486         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Cannot_Inline_Exception_Handler3_Warning"),
         Switch      => gnatwp,
         Restriction => Not_A_Restriction_Id),
      GNAT0487         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Cannot_Inline_Body_Not_Seen_Exp_Warning"),
         Switch      => gnatwp,
         Restriction => Not_A_Restriction_Id),
      GNAT0488         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Cannot_Inline_In_Assertion_Warning"),
         Switch      => gnatwp,
         Restriction => Not_A_Restriction_Id),
      GNAT0489         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Cannot_Inline_In_Default_Expr_Warning"),
         Switch      => gnatwp,
         Restriction => Not_A_Restriction_Id),
      GNAT0490         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Cannot_Inline_Unevaluated_Context_Warning"),
         Switch      => gnatwp,
         Restriction => Not_A_Restriction_Id),
      GNAT0491         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Cannot_Inline_Quantified_Expr_Warning"),
         Switch      => gnatwp,
         Restriction => Not_A_Restriction_Id),
      GNAT0492         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Cannot_Inline_Inside_Predicate_Warning"),
         Switch      => gnatwp,
         Restriction => Not_A_Restriction_Id),
      GNAT0493         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Cannot_Inline_Inside_Invariant_Warning"),
         Switch      => gnatwp,
         Restriction => Not_A_Restriction_Id),
      GNAT0494         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Cannot_Inline_Inside_DIC_Warning"),
         Switch      => gnatwp,
         Restriction => Not_A_Restriction_Id),
      GNAT0495         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Cannot_Inline_Inside_Expr_Function_Warning"),
         Switch      => gnatwp,
         Restriction => Not_A_Restriction_Id),
      GNAT0496         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Cannot_Inline_Inside_Record_Type_Warning"),
         Switch      => gnatwp,
         Restriction => Not_A_Restriction_Id),
      GNAT0497         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Cannot_Inline_Body_Not_Seen_Res_Warning"),
         Switch      => gnatwp,
         Restriction => Not_A_Restriction_Id),
      GNAT0498         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Cannot_Inline_While_Loop_Condition_Warning"),
         Switch      => gnatwp,
         Restriction => Not_A_Restriction_Id),
      GNAT0499         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Cannot_Inline_Parameter_Check_Warning"),
         Switch      => gnatwp,
         Restriction => Not_A_Restriction_Id),
      GNAT0500         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Record_Layout_Performance_Warning"),
         Switch      => gnatw_dot_q,
         Restriction => Not_A_Restriction_Id),
      GNAT0501         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Variant_Layout_Performance_Warning"),
         Switch      => gnatw_dot_q,
         Restriction => Not_A_Restriction_Id),
      GNAT0502         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Dependence_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Dependence),
      GNAT0503         =>
        (Status      => Active,
         Human_Id    =>
           new String'("No_Use_Of_Entity_Restriction_Violation"),
         Switch      => No_Switch_Id,
         Restriction => No_Use_Of_Entity),
      GNAT0504         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Class_Wide_Argument_Not_Controlling_Error"),
         Switch      => No_Switch_Id,
         Restriction => Not_A_Restriction_Id),
      GNAT0505         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Access_Class_Wide_Argument_Not_Controlling_Error"),
         Switch      => No_Switch_Id,
         Restriction => Not_A_Restriction_Id),
      GNAT0506         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Access_Class_Wide_Named_Access_Formal_Error"),
         Switch      => No_Switch_Id,
         Restriction => Not_A_Restriction_Id),
      GNAT0507         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Class_Wide_Type_Declared_In_Body_Error"),
         Switch      => No_Switch_Id,
         Restriction => Not_A_Restriction_Id),
      GNAT0508         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Class_Wide_Operation_Body_Only_Error"),
         Switch      => No_Switch_Id,
         Restriction => Not_A_Restriction_Id),
      GNAT0509         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Class_Wide_Operation_Spec_In_Body_Error"),
         Switch      => No_Switch_Id,
         Restriction => Not_A_Restriction_Id),
      GNAT0510         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Class_Wide_Operation_Nested_In_Subprogram_Error"),
         Switch      => No_Switch_Id,
         Restriction => Not_A_Restriction_Id),
      GNAT0511         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Class_Wide_Operation_Outside_Type_Package_Error"),
         Switch      => No_Switch_Id,
         Restriction => Not_A_Restriction_Id),
      GNAT0512         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Access_Class_Wide_Type_Declared_In_Body_Error"),
         Switch      => No_Switch_Id,
         Restriction => Not_A_Restriction_Id),
      GNAT0513         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Access_Class_Wide_Operation_Body_Only_Error"),
         Switch      => No_Switch_Id,
         Restriction => Not_A_Restriction_Id),
      GNAT0514         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Access_Class_Wide_Operation_Spec_In_Body_Error"),
         Switch      => No_Switch_Id,
         Restriction => Not_A_Restriction_Id),
      GNAT0515         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Access_Class_Wide_Operation_" &
                       "Nested_In_Subprogram_Error"),
         Switch      => No_Switch_Id,
         Restriction => Not_A_Restriction_Id),
      GNAT0516         =>
        (Status      => Active,
         Human_Id    =>
           new String'("Access_Class_Wide_Operation_" &
                       "Outside_Type_Package_Error"),
         Switch      => No_Switch_Id,
         Restriction => Not_A_Restriction_Id));
end Errid.Diagnostic_Repository;
