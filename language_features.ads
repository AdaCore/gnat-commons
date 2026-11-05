------------------------------------------------------------------------------
--                                                                          --
--                         GNAT COMPILER COMPONENTS                         --
--                                                                          --
--                    L A N G U A G E _ F E A T U R E S                     --
--                                                                          --
--                                 S p e c                                  --
--                                                                          --
--            Copyright (C) 2026, Free Software Foundation, Inc.            --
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

--  This package is the registry of the language features that are not part of
--  every language mode GNAT supports. For each such feature it records the
--  modes in which the feature is available: the earliest Ada version that
--  offers it, the level of the GNAT language extensions it needs, if any, the
--  Flare version it was introduced in, if any, and whether pedantic Flare
--  takes it away. Those four fields place a feature in one of four
--  categories:
--
--    * A feature of a particular Ada version. It is available from that
--      version on, selected by the matching -gnat2005, -gnat2012 or
--      -gnat2022 switch or by the corresponding configuration pragma, and
--      available in a Flare unit as well, since a Flare unit is compiled in
--      Ada 2022 mode. Such a feature needs no GNAT extensions and is not part
--      of the Flare language in its own right: Flare inherits it from the Ada
--      version it is based on rather than introducing it, so its Flare
--      version is No_Flare.
--
--    * A GNAT extension that Flare does not include. It is enabled by -gnatX
--      or -gnatX0 and rejected in a Flare unit. The extensions are defined on
--      top of Ada 2022, so such a feature records Ada_2022 on the Ada axis as
--      well as the extension level it needs; the two are required together,
--      which is what the extension switches select together.
--
--    * A Flare extension. It is a feature of Flare from some version on, and
--      it must also be a GNAT extension: Flare extensions mode is Ada plus
--      the backward compatible Flare capabilities, so a capability available
--      there is expressible in Ada and is offered by GNAT under a switch as
--      well. Such a feature is available in both Flare modes.
--
--    * A capability of Ada, or of GNAT, that pedantic Flare takes away.
--      Pedantic Flare is a subset language, so a construct Ada offers may
--      have no counterpart there. Such a feature is available in a regular
--      Ada unit, with or without the GNAT extensions, and in Flare extensions
--      mode, which has to keep accepting Ada; a pedantic unit rejects it. The
--      short-circuit control forms are the example: Flare gives the
--      predefined boolean operators short-circuit semantics, so "and then"
--      and "or else" have no place in a pedantic unit, while Ada code,
--      extensions mode included, keeps them.
--
--      Nothing restores such a feature in a pedantic unit. Unlike the two
--      categories above, the veto is not a matter of a switch that was not
--      given, so it is diagnosed by naming the mode that rejects the feature
--      rather than a mode that would enable it. It is also independent of the
--      two version axes, since a pedantic unit may still turn the GNAT
--      extensions on, and an extension Flare must forbid has to stay
--      forbidden when it does.
--
--  A feature that every mode offers would need no gate at all, and one that
--  pedantic Flare both offers and takes away could never be written. The
--  descriptor rules both out.
--
--  Two subprograms consult the registry. Is_Enabled answers whether a
--  feature is available in the unit being compiled, and is meant for the
--  places that silently accept or reject a construct. Errout.Error_Msg_Feature
--  answers the same question and posts an error tailored to the current mode
--  when the answer is no; it is meant for the places that diagnose a
--  construct. Both must agree, which is why the classification lives here
--  rather than at the point of use.

with Lib;
with Opt;   use Opt;
with Types; use Types;

package Language_Features is

   type Feature_Id is

      --  Features of particular Ada versions. Each of these is available from
      --  the Ada version recorded for it on, and in a Flare unit as well,
      --  since a Flare unit is compiled in Ada 2022 mode.

      --  Ada 2005

     (Feature_Abstract_Interface,
      Feature_Access_Definition_In_Formal_Object,
      Feature_Access_To_Constant,
      Feature_Access_To_Subprogram,
      Feature_Aggregate_Box,
      Feature_Anonymous_Access_Result,
      Feature_Anonymous_Access_Types,
      Feature_Component_Association_Box,
      Feature_Extended_Return_Statement,
      Feature_Formal_Abstract_Subprogram,
      Feature_Limited_Derived_Type,
      Feature_Limited_With,
      Feature_Null_Default_Subprogram,
      Feature_Null_Procedure,
      Feature_Overriding_Indicator,
      Feature_Partial_Parameterization,
      Feature_Private_With,
      Feature_Protected_Interface,
      Feature_String_Expression_In_Raise,
      Feature_Synchronized_Derived_Type,
      Feature_Task_Interface,

      --  Ada 2012

      Feature_Aliased_Parameter,
      Feature_Aspect_Specification,
      Feature_Case_Expression,
      Feature_Container_Iterator,
      Feature_Expression_Function,
      Feature_Formal_Incomplete_Type,
      Feature_If_Expression,
      Feature_Iterator,
      Feature_Object_Image,
      Feature_Quantified_Expression,
      Feature_Raise_Expression,
      Feature_Set_Notation,
      Feature_Subpool_Specification,
      Feature_Use_All_Type,

      --  Ada 2022

      Feature_Access_Definition_In_Loop_Parameter,
      Feature_Aggregate_Aspect,
      Feature_Aggregate_Expression_Function,
      Feature_Aggregate_Notation,
      Feature_Aspect_On_Formal_Parameter,
      Feature_Declare_Expression,
      Feature_Default_For_Formal_Type,
      Feature_Delta_Aggregate,
      Feature_Formal_Type_With_Aspect,
      Feature_Full_Access_Only,
      Feature_Iterated_Component,
      Feature_Iterated_Element,
      Feature_Iterator_Filter,
      Feature_No_Return_Function,
      Feature_Nonscalar_Image,
      Feature_Object_Renaming_Without_Subtype,
      Feature_Pre_Post_On_Access_To_Subprogram,
      Feature_Pre_Post_On_Formal_Subprogram,
      Feature_Reduce_Attribute,
      Feature_Stable_Properties_Aspect,
      Feature_Static_Aspect,
      Feature_Target_Name,
      Feature_Value_In_Renaming,

      --  Features of the Flare language. Each of these appears in the list of
      --  features of Flare 0.1 given by the Flare RFC.

      Feature_At_Attribute,
      Feature_Constructors,
      Feature_Constructor_Make,
      Feature_Continue_Statement,
      Feature_Deep_Delta_Aggregate,
      Feature_Default_Dispatching_Calls,
      Feature_Direct_Attribute_Definition,
      Feature_Expression_Default,
      Feature_External_Initialization,
      Feature_Finalizable,
      Feature_Finally_Statement,
      Feature_First_Controlling_Parameter,
      Feature_Fixed_Lower_Bound,
      Feature_Goto_When,
      Feature_Initialize_Aspect,
      Feature_Local_Declarations,
      Feature_Mutably_Tagged,
      Feature_Raise_When,
      Feature_Return_When,
      Feature_Record_End_Marker,
      Feature_String_Interpolation,
      Feature_Structural_Instantiation,
      Feature_Super_Aspect,
      Feature_Super_Attribute,
      Feature_To_String,
      Feature_Type_Inference,
      Feature_Unsigned_Base_Range,

      --  GNAT language extensions that are not features of Flare. These are
      --  rejected in a Flare unit even though -gnatX or -gnatX0 would accept
      --  them in a regular Ada unit.

      Feature_Case_Pattern_Box,
      Feature_Case_Pattern_Is,
      Feature_Constrained_Generic,
      Feature_Designated_Storage_Model,
      Feature_General_Case_Statement,
      Feature_Implicit_With,
      Feature_Prefixed_View,
      Feature_Static_Intrinsic,
      Feature_Storage_Model_Type,

      --  Capabilities of Ada, or of GNAT, that pedantic Flare takes away.
      --  These are accepted in a regular Ada unit and in Flare extensions
      --  mode, both of which have to keep accepting Ada, and rejected in a
      --  pedantic Flare unit whatever switches are in effect.

      Feature_No_Dynamic_Accessibility_Checks,
      Feature_Short_Circuit_Control_Form);

   type Feature_Descriptor is record
      Name : String_Ptr_Const;
      --  Designation of the feature at the start of the error message posted
      --  by Errout.Error_Msg_Feature. It is the complete designation:
      --  a feature whose message used to name the offending pragma, aspect or
      --  attribute through a % insertion has its own entry here, so that no
      --  caller has to set Error_Msg_Name_1 beforehand. The text may still
      --  contain the ' escape, which protects a letter from being taken for
      --  the start of a reserved word, and it may open with one of the
      --  message-level flags of Errout: | for a non-serious error, so that
      --  compilation carries on past it, or ! for a message that is never
      --  suppressed. Such a flag governs the designation line only, not the
      --  continuation that names the mode to select. Left empty for a feature
      --  that is never diagnosed, only queried.

      Ada_Since : Ada_Version_Type;
      --  The earliest Ada version that offers the feature. Ada_2005,
      --  Ada_2012 and Ada_2022 denote a feature of that version of Ada.
      --  Ada_83 is for a capability every Ada mode offers, which is in the
      --  registry only because pedantic Flare takes it away. Ada_95 is
      --  unused: no feature of that version is gated here. A GNAT extension
      --  records Ada_2022, the Ada version the extensions are defined on top
      --  of, and names the level it needs in Extensions_Level below; the two
      --  are required together.

      Extensions_Level : GNAT_Extensions_Type;
      --  The level of the GNAT language extensions the feature needs, or
      --  No_Extensions when it is not a GNAT extension at all.
      --  Core_Extensions denotes a curated extension, enabled by -gnatX or
      --  -gnatX0, and All_Extensions an experimental one, enabled by -gnatX0
      --  only. Named a level, rather than following the Ada_Since and
      --  Flare_Since fields above, because the extension levels are ordered
      --  by how much they permit and not by when they appeared: there is no
      --  point in time a feature is available since here.

      Flare_Since : Flare_Version_Type;
      --  The first Flare version the feature is part of, or No_Flare if the
      --  feature is not part of the Flare language at all

      Disabled_In_Pedantic_Flare : Boolean;
      --  True for a feature that pedantic Flare takes away. It is tested
      --  ahead of the two version axes, since no switch lifts it, and
      --  diagnosed on its own by Errout.Error_Msg_Feature. Deliberately
      --  independent of the two version axes: a pedantic unit may still turn
      --  the GNAT extensions on, and an extension Flare must forbid has to
      --  stay forbidden when it does.
   end record
     with Predicate =>
       (not Feature_Descriptor.Disabled_In_Pedantic_Flare
          or else Feature_Descriptor.Flare_Since = No_Flare)
       and then
       (Feature_Descriptor.Ada_Since /= Ada_83
          or else Feature_Descriptor.Disabled_In_Pedantic_Flare)
       and then
       (Feature_Descriptor.Flare_Since = No_Flare
          or else Feature_Descriptor.Extensions_Level /= No_Extensions)
       and then
       (Feature_Descriptor.Extensions_Level = No_Extensions
          or else Feature_Descriptor.Ada_Since = Ada_2022);
   --  A feature that pedantic Flare both offers and takes away could never be
   --  written, and one offered by Ada 83, and therefore by every Ada mode, is
   --  in the registry only because pedantic Flare takes it away. A feature of
   --  the Flare language has to be a GNAT extension as well, for the reason
   --  given above; in particular a feature of a given Ada version is not one
   --  of them, since Flare inherits it from the Ada version it is based on. A
   --  GNAT extension records the Ada version the extensions are defined on
   --  top of, so that the Ada axis states the whole of what it needs.

   Feature_Table : constant array (Feature_Id) of Feature_Descriptor :=

     --  Features of Ada 2005

     (Feature_Abstract_Interface =>
        (Name                       => new String'("abstract interface"),
         Ada_Since                  => Ada_2005,
         Extensions_Level           => No_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Access_Definition_In_Formal_Object =>
        (Name                       =>
           new String'("access definition in formal object declaration"),
         Ada_Since                  => Ada_2005,
         Extensions_Level           => No_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Access_To_Constant =>
        (Name                       => new String'("access-to-constant"),
         Ada_Since                  => Ada_2005,
         Extensions_Level           => No_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Access_To_Subprogram =>
        (Name                       => new String'("access-to-subprogram"),
         Ada_Since                  => Ada_2005,
         Extensions_Level           => No_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      --  Feature_Aggregate_Box and Feature_Component_Association_Box are the
      --  same construct, the box of an aggregate, diagnosed at two places in
      --  the parser that name it differently. They are separate entries
      --  because the registry holds one designation per entry.

      Feature_Aggregate_Box =>
        (Name                       => new String'("'<'> in aggregate"),
         Ada_Since                  => Ada_2005,
         Extensions_Level           => No_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Anonymous_Access_Result =>
        (Name                       =>
           new String'("anonymous access result type"),
         Ada_Since                  => Ada_2005,
         Extensions_Level           => No_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Anonymous_Access_Types =>
        (Name                       =>
           new String'("generalized use of anonymous access types"),
         Ada_Since                  => Ada_2005,
         Extensions_Level           => No_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Component_Association_Box =>
        (Name                       =>
           new String'("component association with '<'>"),
         Ada_Since                  => Ada_2005,
         Extensions_Level           => No_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Extended_Return_Statement =>
        (Name                       =>
           new String'("extended return statement"),
         Ada_Since                  => Ada_2005,
         Extensions_Level           => No_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Formal_Abstract_Subprogram =>
        (Name                       =>
           new String'("formal abstract subprogram"),
         Ada_Since                  => Ada_2005,
         Extensions_Level           => No_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Limited_Derived_Type =>
        (Name                       => new String'("LIMITED in derived type"),
         Ada_Since                  => Ada_2005,
         Extensions_Level           => No_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Limited_With =>
        (Name                       => new String'("`LIMITED WITH`"),
         Ada_Since                  => Ada_2005,
         Extensions_Level           => No_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Null_Default_Subprogram =>
        (Name                       => new String'("null default subprogram"),
         Ada_Since                  => Ada_2005,
         Extensions_Level           => No_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Null_Procedure =>
        (Name                       => new String'("null procedure"),
         Ada_Since                  => Ada_2005,
         Extensions_Level           => No_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Overriding_Indicator =>
        (Name                       => new String'("overriding indicator"),
         Ada_Since                  => Ada_2005,
         Extensions_Level           => No_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Partial_Parameterization =>
        (Name                       =>
           new String'("partial parameterization of formal package"),
         Ada_Since                  => Ada_2005,
         Extensions_Level           => No_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Private_With =>
        (Name                       => new String'("`PRIVATE WITH`"),
         Ada_Since                  => Ada_2005,
         Extensions_Level           => No_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Protected_Interface =>
        (Name                       => new String'("protected interface"),
         Ada_Since                  => Ada_2005,
         Extensions_Level           => No_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_String_Expression_In_Raise =>
        (Name                       =>
           new String'("string expression in raise"),
         Ada_Since                  => Ada_2005,
         Extensions_Level           => No_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Synchronized_Derived_Type =>
        (Name                       =>
           new String'("SYNCHRONIZED in derived type"),
         Ada_Since                  => Ada_2005,
         Extensions_Level           => No_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Task_Interface =>
        (Name                       => new String'("task interface"),
         Ada_Since                  => Ada_2005,
         Extensions_Level           => No_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      --  Features of Ada 2012

      Feature_Aliased_Parameter =>
        (Name                       => new String'("ALIASED parameter"),
         Ada_Since                  => Ada_2012,
         Extensions_Level           => No_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Aspect_Specification =>
        (Name                       => new String'("|aspect specification"),
         Ada_Since                  => Ada_2012,
         Extensions_Level           => No_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Case_Expression =>
        (Name                       => new String'("|case expression"),
         Ada_Since                  => Ada_2012,
         Extensions_Level           => No_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Container_Iterator =>
        (Name                       => new String'("container iterator"),
         Ada_Since                  => Ada_2012,
         Extensions_Level           => No_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Expression_Function =>
        (Name                       => new String'("!expression function"),
         Ada_Since                  => Ada_2012,
         Extensions_Level           => No_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Formal_Incomplete_Type =>
        (Name                       => new String'("formal incomplete type"),
         Ada_Since                  => Ada_2012,
         Extensions_Level           => No_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_If_Expression =>
        (Name                       => new String'("|if expression"),
         Ada_Since                  => Ada_2012,
         Extensions_Level           => No_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Iterator =>
        (Name                       => new String'("iterator"),
         Ada_Since                  => Ada_2012,
         Extensions_Level           => No_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Object_Image =>
        (Name                       => new String'("|Object''Image"),
         Ada_Since                  => Ada_2012,
         Extensions_Level           => No_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Quantified_Expression =>
        (Name                       => new String'("quantified expression"),
         Ada_Since                  => Ada_2012,
         Extensions_Level           => No_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Raise_Expression =>
        (Name                       => new String'("raise expression"),
         Ada_Since                  => Ada_2012,
         Extensions_Level           => No_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Set_Notation =>
        (Name                       => new String'("set notation"),
         Ada_Since                  => Ada_2012,
         Extensions_Level           => No_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Subpool_Specification =>
        (Name                       => new String'("|subpool specification"),
         Ada_Since                  => Ada_2012,
         Extensions_Level           => No_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Use_All_Type =>
        (Name                       => new String'("|`USE ALL TYPE`"),
         Ada_Since                  => Ada_2012,
         Extensions_Level           => No_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      --  Features of Ada 2022

      Feature_Access_Definition_In_Loop_Parameter =>
        (Name                       =>
           new String'("access definition in loop parameter"),
         Ada_Since                  => Ada_2022,
         Extensions_Level           => No_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Aggregate_Aspect =>
        (Name                       => new String'("aspect Aggregate"),
         Ada_Since                  => Ada_2022,
         Extensions_Level           => No_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Aggregate_Expression_Function =>
        (Name                       =>
           new String'("!aggregates as expression function"),
         Ada_Since                  => Ada_2022,
         Extensions_Level           => No_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Aggregate_Notation =>
        (Name                       => new String'("aggregate notation"),
         Ada_Since                  => Ada_2022,
         Extensions_Level           => No_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Aspect_On_Formal_Parameter =>
        (Name                       =>
           new String'("aspect on formal parameter"),
         Ada_Since                  => Ada_2022,
         Extensions_Level           => No_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Declare_Expression =>
        (Name                       => new String'("declare expression"),
         Ada_Since                  => Ada_2022,
         Extensions_Level           => No_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Default_For_Formal_Type =>
        (Name                       => new String'("default for formal type"),
         Ada_Since                  => Ada_2022,
         Extensions_Level           => No_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Delta_Aggregate =>
        (Name                       => new String'("delta aggregate"),
         Ada_Since                  => Ada_2022,
         Extensions_Level           => No_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Formal_Type_With_Aspect =>
        (Name                       =>
           new String'("formal type with aspect specification"),
         Ada_Since                  => Ada_2022,
         Extensions_Level           => No_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Full_Access_Only =>
        (Name                       =>
           new String'("aspect ""Full_Access_Only"""),
         Ada_Since                  => Ada_2022,
         Extensions_Level           => No_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Iterated_Component =>
        (Name                       => new String'("iterated component"),
         Ada_Since                  => Ada_2022,
         Extensions_Level           => No_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Iterated_Element =>
        (Name                       => new String'("iterated element"),
         Ada_Since                  => Ada_2022,
         Extensions_Level           => No_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Iterator_Filter =>
        (Name                       => new String'("iterator filter"),
         Ada_Since                  => Ada_2022,
         Extensions_Level           => No_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_No_Return_Function =>
        (Name                       => new String'("No_Return function"),
         Ada_Since                  => Ada_2022,
         Extensions_Level           => No_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Nonscalar_Image =>
        (Name                       => new String'("nonscalar ''Image"),
         Ada_Since                  => Ada_2022,
         Extensions_Level           => No_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Object_Renaming_Without_Subtype =>
        (Name                       =>
           new String'("object renaming without subtype"),
         Ada_Since                  => Ada_2022,
         Extensions_Level           => No_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Pre_Post_On_Access_To_Subprogram =>
        (Name                       =>
           new String'("pre/postcondition on access-to-subprogram"),
         Ada_Since                  => Ada_2022,
         Extensions_Level           => No_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Pre_Post_On_Formal_Subprogram =>
        (Name                       =>
           new String'("pre/postcondition on formal subprogram"),
         Ada_Since                  => Ada_2022,
         Extensions_Level           => No_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Reduce_Attribute =>
        (Name                       => new String'("Reduce attribute"),
         Ada_Since                  => Ada_2022,
         Extensions_Level           => No_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Stable_Properties_Aspect =>
        (Name                       => new String'("aspect Stable_Properties"),
         Ada_Since                  => Ada_2022,
         Extensions_Level           => No_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      --  The aspect itself is a feature of Ada 2022. Giving it to an intrinsic
      --  function is a GNAT extension on top of that, and has its own entry,
      --  Feature_Static_Intrinsic.

      Feature_Static_Aspect =>
        (Name                       => new String'("aspect ""Static"""),
         Ada_Since                  => Ada_2022,
         Extensions_Level           => No_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Target_Name =>
        (Name                       => new String'("target name"),
         Ada_Since                  => Ada_2022,
         Extensions_Level           => No_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Value_In_Renaming =>
        (Name                       => new String'("value in renaming"),
         Ada_Since                  => Ada_2022,
         Extensions_Level           => No_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      --  Features of the Flare language

      Feature_At_Attribute =>
        (Name                       => new String'("attribute At"),
         Ada_Since                  => Ada_2022,
         Extensions_Level           => All_Extensions,
         Flare_Since                => Flare_0_1,
         Disabled_In_Pedantic_Flare => False),

      --  Feature_Constructors covers the parts of the constructor machinery
      --  that are enabled without ever being diagnosed on their own; the
      --  aspects and the attribute that a user writes have their own entries.
      --  ??? It is classified as a core extension because that is what the
      --  test it replaces required, while the aspects and the attribute need
      --  all extensions. The two ought to agree.

      Feature_Constructors =>
        (Name                       => new String'(""),
         Ada_Since                  => Ada_2022,
         Extensions_Level           => Core_Extensions,
         Flare_Since                => Flare_0_1,
         Disabled_In_Pedantic_Flare => False),

      Feature_Constructor_Make =>
        (Name                       => new String'("attribute ""Make"""),
         Ada_Since                  => Ada_2022,
         Extensions_Level           => All_Extensions,
         Flare_Since                => Flare_0_1,
         Disabled_In_Pedantic_Flare => False),

      Feature_Continue_Statement =>
        (Name                       => new String'("continue"),
         Ada_Since                  => Ada_2022,
         Extensions_Level           => All_Extensions,
         Flare_Since                => Flare_0_1,
         Disabled_In_Pedantic_Flare => False),

      Feature_Deep_Delta_Aggregate =>
        (Name                       => new String'("deep delta aggregate"),
         Ada_Since                  => Ada_2022,
         Extensions_Level           => Core_Extensions,
         Flare_Since                => Flare_0_1,
         Disabled_In_Pedantic_Flare => False),

      Feature_Default_Dispatching_Calls =>
        (Name                       =>
           new String'("pragma ""Default_Dispatching_Calls"""),
         Ada_Since                  => Ada_2022,
         Extensions_Level           => All_Extensions,
         Flare_Since                => Flare_0_1,
         Disabled_In_Pedantic_Flare => False),

      Feature_Direct_Attribute_Definition =>
        (Name                       =>
           new String'("direct attribute definition"),
         Ada_Since                  => Ada_2022,
         Extensions_Level           => All_Extensions,
         Flare_Since                => Flare_0_1,
         Disabled_In_Pedantic_Flare => False),

      Feature_Expression_Default =>
        (Name                       =>
           new String'("expression default for formal subprograms"),
         Ada_Since                  => Ada_2022,
         Extensions_Level           => Core_Extensions,
         Flare_Since                => Flare_0_1,
         Disabled_In_Pedantic_Flare => False),

      Feature_External_Initialization =>
        (Name                       =>
           new String'("External_Initialization aspect"),
         Ada_Since                  => Ada_2022,
         Extensions_Level           => All_Extensions,
         Flare_Since                => Flare_0_1,
         Disabled_In_Pedantic_Flare => False),

      --  The Flare RFC does not list generalized finalization among the
      --  features of Flare 0.1, but the conformance testsuite marks it as
      --  such (tests/flare/control_flow/finalizable).

      Feature_Finalizable =>
        (Name                       => new String'("aspect ""Finalizable"""),
         Ada_Since                  => Ada_2022,
         Extensions_Level           => Core_Extensions,
         Flare_Since                => Flare_0_1,
         Disabled_In_Pedantic_Flare => False),

      Feature_Finally_Statement =>
        (Name                       => new String'("the finally construct"),
         Ada_Since                  => Ada_2022,
         Extensions_Level           => All_Extensions,
         Flare_Since                => Flare_0_1,
         Disabled_In_Pedantic_Flare => False),

      Feature_First_Controlling_Parameter =>
        (Name                       =>
           new String'("'First_'Controlling_'Parameter"),
         Ada_Since                  => Ada_2022,
         Extensions_Level           => Core_Extensions,
         Flare_Since                => Flare_0_1,
         Disabled_In_Pedantic_Flare => False),

      Feature_Fixed_Lower_Bound =>
        (Name                       => new String'("fixed-lower-bound array"),
         Ada_Since                  => Ada_2022,
         Extensions_Level           => Core_Extensions,
         Flare_Since                => Flare_0_1,
         Disabled_In_Pedantic_Flare => False),

      Feature_Goto_When =>
        (Name                       => new String'("goto when statement"),
         Ada_Since                  => Ada_2022,
         Extensions_Level           => All_Extensions,
         Flare_Since                => Flare_0_1,
         Disabled_In_Pedantic_Flare => False),

      Feature_Initialize_Aspect =>
        (Name                       => new String'("aspect ""Initialize"""),
         Ada_Since                  => Ada_2022,
         Extensions_Level           => All_Extensions,
         Flare_Since                => Flare_0_1,
         Disabled_In_Pedantic_Flare => False),

      Feature_Local_Declarations =>
        (Name                       =>
           new String'("declarations mixed with statements"),
         Ada_Since                  => Ada_2022,
         Extensions_Level           => Core_Extensions,
         Flare_Since                => Flare_0_1,
         Disabled_In_Pedantic_Flare => False),

      Feature_Mutably_Tagged =>
        (Name                       => new String'("attribute size class"),
         Ada_Since                  => Ada_2022,
         Extensions_Level           => All_Extensions,
         Flare_Since                => Flare_0_1,
         Disabled_In_Pedantic_Flare => False),

      Feature_Raise_When =>
        (Name                       => new String'("raise when statement"),
         Ada_Since                  => Ada_2022,
         Extensions_Level           => All_Extensions,
         Flare_Since                => Flare_0_1,
         Disabled_In_Pedantic_Flare => False),

      Feature_Record_End_Marker =>
        (Name                       => new String'("end record designator"),
         Ada_Since                  => Ada_2022,
         Extensions_Level           => All_Extensions,
         Flare_Since                => Flare_0_1,
         Disabled_In_Pedantic_Flare => False),

      Feature_Return_When =>
        (Name                       => new String'("return when statement"),
         Ada_Since                  => Ada_2022,
         Extensions_Level           => All_Extensions,
         Flare_Since                => Flare_0_1,
         Disabled_In_Pedantic_Flare => False),

      Feature_String_Interpolation =>
        (Name                       => new String'("interpolated string"),
         Ada_Since                  => Ada_2022,
         Extensions_Level           => Core_Extensions,
         Flare_Since                => Flare_0_1,
         Disabled_In_Pedantic_Flare => False),

      Feature_Structural_Instantiation =>
        (Name                       => new String'(""),
         Ada_Since                  => Ada_2022,
         Extensions_Level           => All_Extensions,
         Flare_Since                => Flare_0_1,
         Disabled_In_Pedantic_Flare => False),

      Feature_Super_Aspect =>
        (Name                       => new String'("aspect ""Super"""),
         Ada_Since                  => Ada_2022,
         Extensions_Level           => All_Extensions,
         Flare_Since                => Flare_0_1,
         Disabled_In_Pedantic_Flare => False),

      Feature_Super_Attribute =>
        (Name                       => new String'("attribute ""Super"""),
         Ada_Since                  => Ada_2022,
         Extensions_Level           => All_Extensions,
         Flare_Since                => Flare_0_1,
         Disabled_In_Pedantic_Flare => False),

      Feature_To_String =>
        (Name                       => new String'("attribute ""To_String"""),
         Ada_Since                  => Ada_2022,
         Extensions_Level           => All_Extensions,
         Flare_Since                => Flare_0_1,
         Disabled_In_Pedantic_Flare => False),

      Feature_Type_Inference =>
        (Name                       =>
           new String'("type inference of generic parameters"),
         Ada_Since                  => Ada_2022,
         Extensions_Level           => All_Extensions,
         Flare_Since                => Flare_0_1,
         Disabled_In_Pedantic_Flare => False),

      --  Unsigned_Base_Range is the GNAT form of the range integer types
      --  covered by rfc-range-integer-types.

      Feature_Unsigned_Base_Range =>
        (Name                       => new String'("'Unsigned_'Base_'Range"),
         Ada_Since                  => Ada_2022,
         Extensions_Level           => Core_Extensions,
         Flare_Since                => Flare_0_1,
         Disabled_In_Pedantic_Flare => False),

      --  GNAT language extensions that are not features of Flare

      --  ??? The two gates of case pattern matching are classified as core
      --  extensions because that is what the surrounding tests require. The
      --  feature is documented as an experimental extension, and the rest of
      --  the front end tests All_Extensions_Allowed for it.

      Feature_Case_Pattern_Box =>
        (Name                       => new String'("identifier within box"),
         Ada_Since                  => Ada_2022,
         Extensions_Level           => Core_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Case_Pattern_Is =>
        (Name                       =>
           new String'("IS following component association"),
         Ada_Since                  => Ada_2022,
         Extensions_Level           => Core_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Constrained_Generic =>
        (Name                       => new String'(""),
         Ada_Since                  => Ada_2022,
         Extensions_Level           => All_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Designated_Storage_Model =>
        (Name                       =>
           new String'("aspect ""Designated_Storage_Model"""),
         Ada_Since                  => Ada_2022,
         Extensions_Level           => All_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      --  Feature_General_Case_Statement is the semantic side of case pattern
      --  matching, the one that allows a non-discrete selecting expression.
      --  The two parser gates above are separate entries because they are
      --  tested at a different extension level, see the comment there.

      Feature_General_Case_Statement =>
        (Name                       => new String'(""),
         Ada_Since                  => Ada_2022,
         Extensions_Level           => All_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Implicit_With =>
        (Name                       => new String'(""),
         Ada_Since                  => Ada_2022,
         Extensions_Level           => All_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Prefixed_View =>
        (Name                       => new String'(""),
         Ada_Since                  => Ada_2022,
         Extensions_Level           => Core_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Static_Intrinsic =>
        (Name                       =>
           new String'("aspect ""Static"" on intrinsic function"),
         Ada_Since                  => Ada_2022,
         Extensions_Level           => Core_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Storage_Model_Type =>
        (Name                       =>
           new String'("aspect ""Storage_Model_Type"""),
         Ada_Since                  => Ada_2022,
         Extensions_Level           => All_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      --  Capabilities of Ada, or of GNAT, that pedantic Flare takes away

      --  The restriction No_Dynamic_Accessibility_Checks selects GNAT's
      --  simpler accessibility model, which Flare does not have: Flare
      --  redesigns the accessibility rules in a later version, so for now a
      --  pedantic unit has the Ada model and no way to depart from it. The
      --  restriction needs no switch, hence Ada 83, and no switch takes it
      --  back in a pedantic unit either.

      Feature_No_Dynamic_Accessibility_Checks =>
        (Name                       =>
           new String'("restriction ""No_Dynamic_Accessibility_Checks"""),
         Ada_Since                  => Ada_83,
         Extensions_Level           => No_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => True),

      --  Pedantic Flare gives the predefined boolean operators short-circuit
      --  semantics, so the short-circuit control forms of Ada have no place
      --  there: what they express is what the operators already mean. The
      --  forms need no switch, hence Ada 83, and no switch takes them back in
      --  a pedantic unit either.
      --
      --  Note that the semantics of the operators themselves is not a feature
      --  of this registry. A feature has to name the earliest Ada version
      --  offering it, and the GNAT extension levels are the top of that
      --  scale, so any entry here would report the feature enabled by -gnatX,
      --  and one that is part of Flare would report it enabled in Flare
      --  extensions mode as well; neither of those may change the meaning of
      --  an operator. The semantics is selected by Opt.Short_Circuit_And_Or
      --  instead, which Lib.Set_Flare_Mode_From_Pragma sets for a pedantic
      --  unit.

      Feature_Short_Circuit_Control_Form =>
        (Name                       =>
           new String'("short-circuit control form"),
         Ada_Since                  => Ada_83,
         Extensions_Level           => No_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => True));

   function Is_Disabled_By_Pedantic_Flare
     (Feature  : Feature_Id;
      Flare    : Flare_Version_Type;
      Pedantic : Boolean) return Boolean
   is
     (Flare /= No_Flare
        and then Pedantic
        and then Feature_Table (Feature).Disabled_In_Pedantic_Flare);
   --  True if the given language mode is pedantic Flare and Feature is one of
   --  the capabilities pedantic Flare takes away. No switch lifts this, which
   --  is why it is tested ahead of the two version axes below and diagnosed on
   --  its own by Errout.Error_Msg_Feature.

   function Is_Disabled_By_Pedantic_Flare (Feature : Feature_Id) return Boolean
   is
     (Is_Disabled_By_Pedantic_Flare
        (Feature, Opt.Flare_Version, Opt.Flare_Pedantic));
   --  Same, for the unit being compiled

   function Is_Enabled_In_Mode
     (Feature    : Feature_Id;
      Ada_Mode   : Ada_Version_Type;
      Extensions : GNAT_Extensions_Type;
      Flare      : Flare_Version_Type;
      Pedantic   : Boolean) return Boolean
   is
     (not Is_Disabled_By_Pedantic_Flare (Feature, Flare, Pedantic)
      and then
        ((Ada_Mode >= Feature_Table (Feature).Ada_Since
            and then Extensions >= Feature_Table (Feature).Extensions_Level)
           or else
             (Feature_Table (Feature).Flare_Since /= No_Flare
                and then Flare >= Feature_Table (Feature).Flare_Since)));
   --  True if a unit compiled in the given language mode offers Feature,
   --  either because the Ada version that offers it is in effect together
   --  with the extension level it needs, or because the Flare version the
   --  unit requested offers it; and unless pedantic Flare takes it away. The
   --  Ada version and the extension level are one grant, conjoined: an
   --  extension is defined on top of Ada 2022 and needs both halves, while a
   --  feature of an Ada version needs no extensions, so the second half is
   --  trivially met for it. The Flare version is the alternative grant, which
   --  is what makes a Flare unit offer the Flare features without the
   --  extension switches, and it needs the guard the other two do not:
   --  No_Flare stands both for a unit that is not a Flare unit and for a
   --  feature that is not part of Flare, and those two must not match.
   --  This is the one place the rule is written; the two functions below
   --  project it onto the unit being compiled and onto an already analyzed
   --  unit.

   function Is_Enabled (Feature : Feature_Id) return Boolean is
     (Is_Enabled_In_Mode
        (Feature,
         Ada_Version,
         Opt.GNAT_Extensions,
         Opt.Flare_Version,
         Opt.Flare_Pedantic));
   --  True if Feature is available in the unit being compiled, according to
   --  the configuration switches in effect.

   function Is_Enabled_In_Unit
     (Feature : Feature_Id;
      U       : Unit_Number_Type) return Boolean
   is
     (Is_Enabled_In_Mode
        (Feature,
         Lib.Unit_Ada_Version (U),
         Lib.Unit_GNAT_Extensions (U),
         Lib.Flare_Version (U),
         Lib.Flare_Pedantic (U)));
   --  True if Feature was available in unit U, according to the language mode
   --  recorded on it. This is what a cross-unit decision has to consult: by
   --  the time another unit is being compiled, the configuration switches
   --  describe that other unit rather than U. The Flare state of a unit is
   --  recorded when its own Flare pragma is seen and when its analysis
   --  completes, so U should be a unit that has been analyzed.

end Language_Features;
