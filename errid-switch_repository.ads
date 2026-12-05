------------------------------------------------------------------------------
--                                                                          --
--                         GNAT COMPILER COMPONENTS                         --
--                                                                          --
--              E R R I D . S W I T C H _ R E P O S I T O R Y               --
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

with Types; use Types;

package Errid.Switch_Repository is

   type Switch_Type is record

      Status : Status_Type := Active;
      --  The status will indicate whether the switch is currently active,
      --  or has been deprecated. A deprecated switch will not control
      --  diagnostics, and will not be emitted by the GNAT usage.

      Human_Id : String_Ptr := null;
      --  The Human_Id will be a unique and stable string-based ID which
      --  identifies the content of the switch within the switch registry.
      --  This ID will appear in SARIF readers.

      Short_Name : String_Ptr := null;
      --  The Short_Name will denote the -gnatXX name of the switch.

      Description : String_Ptr := null;
      --  The description will contain the description of the switch, as it is
      --  currently emitted by the GNAT usage.

      Documentation_Url : String_Ptr := null;
      --  The documentation_url will point to the AdaCore documentation site
      --  for the switch.

      Diagnostics : Diagnostic_Id_Array_Access := null;
      --  Diagnostics that are activated by the given switch.

   end record;

   Switches : constant array (Switch_Id) of Switch_Type :=
     (No_Switch_Id       => <>,
      gnatwb             =>
        (Human_Id          => new String'("Warn_On_Bad_Fixed_Value"),
         Status            => Active,
         Short_Name        => new String'("gnatwb"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(1 => GNAT0361)),
      gnatwc             =>
        (Human_Id          => new String'("Constant_Condition_Warnings"),
         Status            => Active,
         Short_Name        => new String'("gnatwc"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(
             GNAT0283, GNAT0284, GNAT0285, GNAT0286, GNAT0287,
             GNAT0288, GNAT0289, GNAT0290, GNAT0291, GNAT0292,
             GNAT0293)),
      gnatwd             =>
        --  TODO: is this a subcheck of general gnatwu?
        (Human_Id          => new String'("Warn_On_Dereference"),
         Status            => Active,
         Short_Name        => new String'("gnatwd"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(
             GNAT0325, GNAT0326, GNAT0327, GNAT0328,
             GNAT0351, GNAT0352, GNAT0353)),
      gnatwf             =>
        (Human_Id          => new String'("Check_Unreferenced_Formals"),
         Status            => Active,
         Short_Name        => new String'("gnatwf"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(GNAT0359, GNAT0360)),
      gnatwg             =>
        (Human_Id          => new String'("Warn_On_Unrecognized_Pragma"),
         Status            => Active,
         Short_Name        => new String'("gnatwg"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(1 => GNAT0343)),
      gnatwh             =>
        (Human_Id          => new String'("Warn_On_Hiding"),
         Status            => Active,
         Short_Name        => new String'("gnatwh"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(
             GNAT0337, GNAT0338, GNAT0440, GNAT0441, GNAT0442)),
      gnatwi             =>
        (Human_Id          => new String'("Implementation_Unit_Warnings"),
         Status            => Active,
         Short_Name        => new String'("gnatwi"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(
             GNAT0321, GNAT0322, GNAT0323, GNAT0324)),
      gnatwj             =>
        (Human_Id          => new String'("Warn_On_Obsolescent_Feature"),
         Status            => Active,
         Short_Name        => new String'("gnatwj"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(
             GNAT0159, GNAT0160, GNAT0161, GNAT0162, GNAT0163,
             GNAT0164, GNAT0165, GNAT0166, GNAT0167, GNAT0168,
             GNAT0169, GNAT0170, GNAT0171, GNAT0172, GNAT0173,
             GNAT0174, GNAT0175, GNAT0176, GNAT0177, GNAT0178,
             GNAT0179, GNAT0180, GNAT0181, GNAT0182, GNAT0183,
             GNAT0184, GNAT0185, GNAT0186, GNAT0187, GNAT0188,
             GNAT0189, GNAT0190, GNAT0191, GNAT0192, GNAT0193,
             GNAT0194, GNAT0195)),
      gnatwk             =>
        (Human_Id          => new String'("Warn_On_Constant"),
         Status            => Active,
         Short_Name        => new String'("gnatwk"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(GNAT0007, GNAT0008, GNAT0009)),
      gnatwl             =>
        (Human_Id          => new String'("Elab_Warnings"),
         Status            => Active,
         Short_Name        => new String'("gnatwl"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(
             GNAT0313, GNAT0314, GNAT0315)),
      gnatwm             =>
        (Human_Id          => new String'("Warn_On_Modified_Unread"),
         Status            => Active,
         Short_Name        => new String'("gnatwm"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(
             GNAT0366, GNAT0367, GNAT0369)),
      gnatwo             =>
        (Human_Id          => new String'("Address_Clause_Overlay_Warnings"),
         Status            => Active,
         Short_Name        => new String'("gnatwo"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(
             GNAT0344, GNAT0423, GNAT0424, GNAT0425, GNAT0426)),
      gnatwp             =>
        (Human_Id          => new String'("Ineffective_Inline_Warnings"),
         Status            => Active,
         Short_Name        => new String'("gnatwp"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(
             GNAT0342, GNAT0467, GNAT0468, GNAT0469, GNAT0470,
             GNAT0471, GNAT0472, GNAT0473, GNAT0474, GNAT0475,
             GNAT0476, GNAT0477, GNAT0478, GNAT0479, GNAT0480,
             GNAT0481, GNAT0482, GNAT0483, GNAT0484, GNAT0485,
             GNAT0486, GNAT0487, GNAT0488, GNAT0489, GNAT0490,
             GNAT0491, GNAT0492, GNAT0493, GNAT0494, GNAT0495,
             GNAT0496, GNAT0497, GNAT0498, GNAT0499)),
      gnatwq             =>
        (Human_Id          =>
           new String'("Warn_On_Questionable_Missing_Parens"),
         Status            => Active,
         Short_Name        => new String'("gnatwq"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(GNAT0339, GNAT0340)),
      gnatwr             =>
        (Human_Id          => new String'("Warn_On_Redundant_Constructs"),
         Status            => Active,
         Short_Name        => new String'("gnatwr"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(
             GNAT0196, GNAT0197, GNAT0198, GNAT0199, GNAT0200,
             GNAT0201, GNAT0202, GNAT0203, GNAT0204, GNAT0205,
             GNAT0206, GNAT0207, GNAT0208, GNAT0209, GNAT0210,
             GNAT0211, GNAT0212, GNAT0213, GNAT0214, GNAT0215,
             GNAT0216, GNAT0217, GNAT0218, GNAT0219, GNAT0220,
             GNAT0221, GNAT0222, GNAT0223, GNAT0224, GNAT0225,
             GNAT0226, GNAT0227, GNAT0228, GNAT0229, GNAT0230,
             GNAT0231, GNAT0232, GNAT0233, GNAT0234, GNAT0235,
             GNAT0449)),
      gnatwt             =>
        (Human_Id          => new String'("Warn_On_Deleted_Code"),
         Status            => Active,
         Short_Name        => new String'("gnatwt"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(1 => GNAT0362)),
      gnatwu             =>
        (Human_Id          => new String'("Warn_On_Unused_Entities"),
         Status            => Active,
         Short_Name        => new String'("gnatwu"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(
             GNAT0236, GNAT0237, GNAT0238, GNAT0239, GNAT0240,
             GNAT0241, GNAT0242, GNAT0243, GNAT0244, GNAT0245,
             GNAT0246, GNAT0247, GNAT0248, GNAT0249, GNAT0250,
             GNAT0251, GNAT0252, GNAT0253, GNAT0254, GNAT0255,
             GNAT0256, GNAT0257, GNAT0258, GNAT0259, GNAT0260,
             GNAT0261, GNAT0262, GNAT0263, GNAT0264)),
      gnatwv             =>
        (Human_Id          => new String'("Warn_On_No_Value_Assigned"),
         Status            => Active,
         Short_Name        => new String'("gnatwv"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(
             GNAT0345, GNAT0354, GNAT0355, GNAT0356,
             GNAT0357, GNAT0358)),
      gnatww             =>
        (Human_Id          => new String'("Warn_On_Assumed_Low_Bound"),
         Status            => Active,
         Short_Name        => new String'("gnatww"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(
             GNAT0363, GNAT0364, GNAT0365,
             GNAT0450, GNAT0451, GNAT0452, GNAT0453, GNAT0454)),
      gnatwx             =>
        (Human_Id          => new String'("Warn_On_Export_Import"),
         Status            => Active,
         Short_Name        => new String'("gnatwx"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(
             GNAT0265, GNAT0266, GNAT0267, GNAT0268, GNAT0269,
             GNAT0270, GNAT0271, GNAT0272, GNAT0273, GNAT0274,
             GNAT0275, GNAT0276, GNAT0277, GNAT0278, GNAT0279,
             GNAT0280, GNAT0281, GNAT0282)),
      gnatwy             =>
        (Human_Id          => new String'("Warn_On_Ada_Compatibility_Issues"),
         Status            => Active,
         Short_Name        => new String'("gnatwy"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(
             GNAT0294, GNAT0295, GNAT0296, GNAT0297, GNAT0298,
             GNAT0299, GNAT0300, GNAT0301, GNAT0302, GNAT0303,
             GNAT0304, GNAT0305, GNAT0306, GNAT0307, GNAT0308)),
      gnatwz             =>
        (Human_Id          => new String'("Warn_On_Unchecked_Conversion"),
         Status            => Active,
         Short_Name        => new String'("gnatwz"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(
             GNAT0309, GNAT0310, GNAT0311, GNAT0312)),
      gnatw_dot_a        =>
        (Human_Id          => new String'("Warn_On_Assertion_Failure"),
         Status            => Active,
         Short_Name        => new String'("gnatw.a"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(
             GNAT0331, GNAT0332, GNAT0447, GNAT0448)),
      gnatw_dot_b        =>
        (Human_Id          => new String'("Warn_On_Biased_Representation"),
         Status            => Active,
         Short_Name        => new String'("gnatw.b"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(
             GNAT0408, GNAT0409, GNAT0410, GNAT0411)),
      gnatw_dot_c        =>
        (Human_Id          => new String'("Warn_On_Unrepped_Components"),
         Status            => Active,
         Short_Name        => new String'("gnatw.c"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(1 => GNAT0370)),
      gnatw_dot_f        =>
        (Human_Id          => new String'("Warn_On_Elab_Access"),
         Status            => Active,
         Short_Name        => new String'("gnatw.f"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(1 => GNAT0371)),
      gnatw_dot_h        =>
        (Human_Id          => new String'("Warn_On_Record_Holes"),
         Status            => Active,
         Short_Name        => new String'("gnatw.h"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(1 => GNAT0372)),
      gnatw_dot_i        =>
        (Human_Id          => new String'("Warn_On_Overlap"),
         Status            => Active,
         Short_Name        => new String'("gnatw.i"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(1 => GNAT0422)),
      gnatw_dot_j        =>
        (Human_Id          => new String'("Warn_On_Late_Primitives"),
         Status            => Active,
         Short_Name        => new String'("gnatw.j"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(1 => GNAT0316)),
      gnatw_dot_k        =>
        (Human_Id          => new String'("Warn_On_Standard_Redefinition"),
         Status            => Active,
         Short_Name        => new String'("gnatw.k"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(1 => GNAT0349)),
      gnatw_dot_l        =>
        (Human_Id          => new String'("List_Inherited_Aspects"),
         Status            => Active,
         Short_Name        => new String'("gnatw.l"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(
             GNAT0350, GNAT0427, GNAT0428, GNAT0429)),
      gnatw_dot_m        =>
        (Human_Id          => new String'("Warn_On_Suspicious_Modulus_Value"),
         Status            => Active,
         Short_Name        => new String'("gnatw.m"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(
             GNAT0386, GNAT0387, GNAT0388, GNAT0389)),
      gnatw_dot_n        =>
        (Human_Id          => new String'("Warn_On_Atomic_Synchronization"),
         Status            => Active,
         Short_Name        => new String'("gnatw.n"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(GNAT0373, GNAT0374)),
      gnatw_dot_o        =>
        (Human_Id          => new String'("Warn_On_All_Unread_Out_Parameters"),
         Status            => Active,
         Short_Name        => new String'("gnatw.o"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(GNAT0368, GNAT0375)),
      gnatw_dot_p        =>
        (Human_Id          => new String'("Warn_On_Parameter_Order"),
         Status            => Active,
         Short_Name        => new String'("gnatw.p"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(1 => GNAT0376)),
      gnatw_dot_q        =>
        (Human_Id          => new String'("Warn_On_Questionable_Layout"),
         Status            => Active,
         Short_Name        => new String'("gnatw.q"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(GNAT0500, GNAT0501)),
      gnatw_dot_r        =>
        (Human_Id          => new String'("Warn_On_Object_Renames_Function"),
         Status            => Active,
         Short_Name        => new String'("gnatw.r"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(1 => GNAT0377)),
      gnatw_dot_s        =>
        (Human_Id          => new String'("Warn_On_Overridden_Size"),
         Status            => Active,
         Short_Name        => new String'("gnatw.s"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(GNAT0378, GNAT0379)),
      gnatw_dot_t        =>
        (Human_Id          => new String'("Warn_On_Suspicious_Contract"),
         Status            => Active,
         Short_Name        => new String'("gnatw.t"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(
             GNAT0333, GNAT0334, GNAT0430, GNAT0431, GNAT0432,
             GNAT0433, GNAT0434, GNAT0435, GNAT0436, GNAT0437,
             GNAT0438, GNAT0439)),
      gnatw_dot_u        =>
        (Human_Id          =>
           new String'("Warn_On_Unordered_Enumeration_Type"),
         Status            => Active,
         Short_Name        => new String'("gnatw.u"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(GNAT0390, GNAT0391, GNAT0392)),
      gnatw_dot_v        =>
        (Human_Id          => new String'("Warn_On_Reverse_Bit_Order"),
         Status            => Active,
         Short_Name        => new String'("gnatw.v"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(
             GNAT0393, GNAT0394, GNAT0395, GNAT0396, GNAT0397,
             GNAT0455, GNAT0456)),
      gnatw_dot_w        =>
        (Human_Id          => new String'("Warn_On_Warnings_Off"),
         Status            => Active,
         Short_Name        => new String'("gnatw.w"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(
             GNAT0398, GNAT0399, GNAT0400, GNAT0401, GNAT0402)),
      gnatw_dot_x        =>
        (Human_Id          =>
           new String'("Warn_No_Exception_Propagation_Active"),
         Status            => Active,
         Short_Name        => new String'("gnatw.x"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(
             GNAT0403, GNAT0404, GNAT0405, GNAT0406, GNAT0407)),
      gnatw_dot_y        =>
        (Human_Id          => new String'("List_Body_Required_Info"),
         Status            => Active,
         Short_Name        => new String'("gnatw.y"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(
             GNAT0335, GNAT0336, GNAT0444, GNAT0445, GNAT0446)),
      gnatw_dot_z        =>
        (Human_Id          => new String'("Warn_On_Size_Alignment"),
         Status            => Active,
         Short_Name        => new String'("gnatw.z"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(GNAT0329, GNAT0330)),
      gnatw_underscore_a =>
        (Human_Id          => new String'("Warn_On_Anonymous_Allocators"),
         Status            => Active,
         Short_Name        => new String'("gnatw_a"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(1 => GNAT0346)),
      gnatw_underscore_c =>
        (Human_Id          =>
           new String'("Warn_On_Unknown_Compile_Time_Warning"),
         Status            => Active,
         Short_Name        => new String'("gnatw_c"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(1 => GNAT0347)),
      gnatw_underscore_j =>
        (Human_Id          =>
           new String'("Warn_On_Non_Dispatching_Primitives"),
         Status            => Active,
         Short_Name        => new String'("gnatw_j"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(
             GNAT0317, GNAT0318, GNAT0319, GNAT0320)),
      gnatw_underscore_l =>
        (Human_Id          => new String'("Warn_On_Inherently_Limited_Types"),
         Status            => Active,
         Short_Name        => new String'("gnatw_l"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(1 => GNAT0380)),
      gnatw_underscore_p =>
        (Human_Id          => new String'("Warn_On_Pedantic_Checks"),
         Status            => Active,
         Short_Name        => new String'("gnatw_p"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(GNAT0381, GNAT0382)),
      gnatw_underscore_q =>
        (Human_Id          => new String'("Warn_On_Ignored_Equality"),
         Status            => Active,
         Short_Name        => new String'("gnatw_q"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(1 => GNAT0341)),
      gnatw_underscore_r =>
        (Human_Id          => new String'("Warn_On_Component_Order"),
         Status            => Active,
         Short_Name        => new String'("gnatw_r"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(GNAT0348, GNAT0443)),
      gnatw_underscore_s =>
        (Human_Id          =>
           new String'("Warn_On_Ineffective_Predicate_Test"),
         Status            => Active,
         Short_Name        => new String'("gnatw_s"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(GNAT0383, GNAT0384, GNAT0385)),
      --  NOTE: this flag is usually followed by a number specfifying the
      --  indentation level. We encode all of these warnings as -gnaty0
      --  irregardless of the actual numeric value.
      gnaty              =>
        (Human_Id          => new String'("Style_Check_Indentation_Level"),
         Status            => Active,
         Short_Name        => new String'("gnaty0"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(GNAT0131, GNAT0132)),
      gnatya             =>
        (Human_Id          => new String'("Style_Check_Attribute_Casing"),
         Status            => Active,
         Short_Name        => new String'("gnatya"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(1 => GNAT0110)),
      gnatyaa            =>
        (Human_Id          => new String'("Address_Clause_Overlay_Warnings"),
         Status            => Active,
         Short_Name        => new String'("gnatyA"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(GNAT0111, GNAT0112)),
      gnatyb             =>
        (Human_Id          => new String'("Style_Check_Blanks_At_End"),
         Status            => Active,
         Short_Name        => new String'("gnatyb"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(1 => GNAT0113)),
      gnatybb            =>
        --  NOTE: in live documentation it is called "Check Boolean operators"
        (Human_Id          => new String'("Style_Check_Boolean_And_Or"),
         Status            => Active,
         Short_Name        => new String'("gnatyB"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(GNAT0114, GNAT0115)),
      gnatyc             =>
        (Human_Id          => new String'("Style_Check_Comments_Double_Space"),
         Status            => Active,
         Short_Name        => new String'("gnatyc"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'
             (GNAT0116, GNAT0117, GNAT0119, GNAT0120)),
      gnatycc            =>
        (Human_Id          => new String'("Style_Check_Comments_Single_Space"),
         Status            => Active,
         Short_Name        => new String'("gnatyC"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(1 => GNAT0118)),
      gnatyd             =>
        (Human_Id          => new String'("Style_Check_DOS_Line_Terminator"),
         Status            => Active,
         Short_Name        => new String'("gnatyd"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(1 => GNAT0121)),
      gnatydd            =>
        (Human_Id          => new String'("Style_Check_Mixed_Case_Decls"),
         Status            => Active,
         Short_Name        => new String'("gnatyD"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(1 => GNAT0122)),
      gnatye             =>
        (Human_Id          => new String'("Style_Check_End_Labels"),
         Status            => Active,
         Short_Name        => new String'("gnatye"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(GNAT0123, GNAT0124)),
      gnatyf             =>
        (Human_Id          => new String'("Style_Check_Form_Feeds"),
         Status            => Active,
         Short_Name        => new String'("gnatyf"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(GNAT0125, GNAT0126)),
      gnatyh             =>
        (Human_Id          => new String'("Style_Check_Horizontal_Tabs"),
         Status            => Active,
         Short_Name        => new String'("gnatyh"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(1 => GNAT0127)),
      gnatyi             =>
        (Human_Id          => new String'("Style_Check_If_Then_Layout"),
         Status            => Active,
         Short_Name        => new String'("gnatyi"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(1 => GNAT0128)),
      gnatyii            =>
        (Human_Id          => new String'("Style_Check_Mode_In"),
         Status            => Active,
         Short_Name        => new String'("gnatyI"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(1 => GNAT0129)),
      gnatyk             =>
        (Human_Id          => new String'("Style_Check_Keyword_Casing"),
         Status            => Active,
         Short_Name        => new String'("gnatyk"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(1 => GNAT0130)),
      gnatyl             =>
        (Human_Id          => new String'("Style_Check_Layout"),
         Status            => Active,
         Short_Name        => new String'("gnatyl"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'
             (GNAT0133, GNAT0134, GNAT0135,
              GNAT0136, GNAT0137, GNAT0138)),
      gnatyll            =>
        (Human_Id          => new String'("Style_Check_Max_Nesting_Level"),
         Status            => Active,
         Short_Name        => new String'("gnatyL"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(1 => GNAT0139)),
      gnatym             =>
        (Human_Id          => new String'("Style_Check_Max_Line_Length"),
         Status            => Active,
         Short_Name        => new String'("gnatym"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       => null),
      gnatymm            =>
        --  TODO: May contain line length
        (Human_Id          => new String'("Style_Check_Max_Line_Length"),
         Status            => Active,
         Short_Name        => new String'("gnatyM"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(1 => GNAT0140)),
      gnatyn             =>
        (Human_Id          => new String'("Style_Check_Standard"),
         Status            => Active,
         Short_Name        => new String'("gnatyn"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(1 => GNAT0141)),
      gnatyo             =>
        (Human_Id          => new String'("Style_Check_Order_Subprograms"),
         Status            => Active,
         Short_Name        => new String'("gnatyo"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(1 => GNAT0142)),
      gnatyoo            =>
        (Human_Id          => new String'("Style_Check_Missing_Overriding"),
         Status            => Active,
         Short_Name        => new String'("gnatyO"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(GNAT0143, GNAT0144, GNAT0145)),
      gnatyp             =>
        (Human_Id          => new String'("Style_Check_Pragma_Casing"),
         Status            => Active,
         Short_Name        => new String'("gnatyp"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(1 => GNAT0146)),
      gnatyr             =>
        (Human_Id          => new String'("Style_Check_References"),
         Status            => Active,
         Short_Name        => new String'("gnatyr"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(1 => GNAT0147)),
      gnatys             =>
        (Human_Id          => new String'("Style_Check_Specs"),
         Status            => Active,
         Short_Name        => new String'("gnatys"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(1 => GNAT0148)),
      gnatyss            =>
        (Human_Id          => new String'("Style_Check_Separate_Stmt_Lines"),
         Status            => Active,
         Short_Name        => new String'("gnatyS"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(GNAT0149, GNAT0150)),
      gnatytt            =>
        (Human_Id          => new String'("Style_Check_Tokens"),
         Status            => Active,
         Short_Name        => new String'("gnatyt"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(GNAT0151, GNAT0152, GNAT0153)),
      gnatyu             =>
        (Human_Id          => new String'("Style_Check_Blank_Lines"),
         Status            => Active,
         Short_Name        => new String'("gnatyu"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(GNAT0154, GNAT0155, GNAT0156)),
      gnatyx             =>
        (Human_Id          => new String'("Style_Check_Xtra_Parens"),
         Status            => Active,
         Short_Name        => new String'("gnatyx"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(1 => GNAT0157)),
      gnatyz             =>
        (Human_Id          =>
           new String'("Style_Check_Xtra_Parens_Precedence"),
         Status            => Active,
         Short_Name        => new String'("gnatyz"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(1 => GNAT0158)),
      gnatel             =>
        (Human_Id          => new String'("Display_Elaboration_Messages"),
         Status            => Active,
         Short_Name        => new String'("gnatel"),
         Description       => null,
         Documentation_Url => null,
         Diagnostics       =>
           new Diagnostic_Id_Array'(
             GNAT0412, GNAT0413, GNAT0414, GNAT0415, GNAT0416,
             GNAT0417, GNAT0418, GNAT0419, GNAT0420, GNAT0421,
             GNAT0459, GNAT0460, GNAT0461, GNAT0462, GNAT0463,
             GNAT0464, GNAT0465, GNAT0466)));

   function Get_Switch_Id (Name : String) return Switch_Id;
   --  Find the Switch_Id with a given Short_Name.

end Errid.Switch_Repository;
