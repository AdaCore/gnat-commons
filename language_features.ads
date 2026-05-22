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
--  standard Ada. For each such feature it records the language modes in which
--  the feature is available: the GNAT language extension level that enables
--  it, and the Flare version it was introduced in, if any. Those two fields
--  place a feature in one of three categories:
--
--    * A GNAT extension that Flare does not include. It is enabled by -gnatX
--      or -gnatX0 and rejected in a Flare unit.
--
--    * A Flare extension. It is a feature of Flare from some version on, and
--      it must also be a GNAT extension: Flare extensions mode is Ada plus
--      the backward compatible Flare capabilities, so a capability available
--      there is expressible in Ada and is offered by GNAT under a switch as
--      well. Such a feature is available in both Flare modes.
--
--    * A Flare feature that no GNAT switch enables, because it is not
--      backward compatible with Ada. Predefined boolean operators that short
--      circuit by default are the example: the meaning of existing Ada code
--      would change. Extensions mode has to keep accepting Ada, so such a
--      feature is available in pedantic Flare only. A feature in this
--      category is recognized by having no GNAT extension level.
--
--  A feature that neither a GNAT switch nor a Flare version enables would be
--  reachable in no mode at all, which the descriptor rules out.
--
--  Two subprograms consult the registry. Is_Enabled answers whether a
--  feature is available in the unit being compiled, and is meant for the
--  places that silently accept or reject a construct.
--  Errout.Error_Msg_GNAT_Extension answers the same question and posts an
--  error tailored to the current mode when the answer is no; it is meant for
--  the places that diagnose a construct. Both must agree, which is why the
--  classification lives here rather than at the point of use.

with Lib;
with Opt;   use Opt;
with Types; use Types;

package Language_Features is

   type GNAT_Extension_Level is
     (Not_A_GNAT_Extension,
      Core_Extension,
      Experimental_Extension);
   --  The GNAT language extension level that enables a feature.
   --  Not_A_GNAT_Extension is for a feature that no GNAT switch enables, that
   --  is, one that is not backward compatible with Ada and is therefore only
   --  available in pedantic Flare. Core_Extension is for the curated
   --  extensions enabled by -gnatX and -gnatX0, Experimental_Extension for
   --  the experimental ones enabled by -gnatX0 only.

   type Feature_Id is

      --  Features of the Flare language. Each of these appears in the list of
      --  features of Flare 0.1 given by the Flare RFC.

     (Feature_At_Attribute,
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
      Feature_Storage_Model_Type);

   type Feature_Descriptor is record
      Name : String_Ptr_Const;
      --  Designation of the feature at the start of the error message posted
      --  by Errout.Error_Msg_GNAT_Extension. It is the complete designation:
      --  a feature whose message used to name the offending pragma, aspect or
      --  attribute through a % insertion has its own entry here, so that no
      --  caller has to set Error_Msg_Name_1 beforehand. The text may still
      --  contain the ' escape, which protects a letter from being taken for
      --  the start of a reserved word. Left empty for a feature that is never
      --  diagnosed, only queried.

      In_GNAT : GNAT_Extension_Level;
      --  The GNAT language extension level that enables the feature

      Flare_Since : Flare_Version_Type;
      --  The first Flare version the feature is part of, or No_Flare if the
      --  feature is not part of the Flare language at all
   end record
     with Predicate =>
       (Feature_Descriptor.In_GNAT /= Not_A_GNAT_Extension
          or else Feature_Descriptor.Flare_Since /= No_Flare);
   --  A feature enabled by neither axis could never be written, so at least
   --  one of the two must select a mode. A descriptor with no GNAT extension
   --  level describes a feature of pedantic Flare only, see above.

   Feature_Table : constant array (Feature_Id) of Feature_Descriptor :=

     --  Features of the Flare language

     (Feature_At_Attribute =>
        (Name        => new String'("attribute At"),
         In_GNAT     => Experimental_Extension,
         Flare_Since => Flare_0_1),

      --  Feature_Constructors covers the parts of the constructor machinery
      --  that are enabled without ever being diagnosed on their own; the
      --  aspects and the attribute that a user writes have their own entries.
      --  ??? It is classified as a core extension because that is what the
      --  test it replaces required, while the aspects and the attribute need
      --  all extensions. The two ought to agree.

      Feature_Constructors =>
        (Name        => new String'(""),
         In_GNAT     => Core_Extension,
         Flare_Since => Flare_0_1),

      Feature_Constructor_Make =>
        (Name        => new String'("attribute ""Make"""),
         In_GNAT     => Experimental_Extension,
         Flare_Since => Flare_0_1),

      Feature_Continue_Statement =>
        (Name        => new String'("continue"),
         In_GNAT     => Experimental_Extension,
         Flare_Since => Flare_0_1),

      Feature_Deep_Delta_Aggregate =>
        (Name        => new String'("deep delta aggregate"),
         In_GNAT     => Core_Extension,
         Flare_Since => Flare_0_1),

      Feature_Default_Dispatching_Calls =>
        (Name        => new String'("pragma ""Default_Dispatching_Calls"""),
         In_GNAT     => Experimental_Extension,
         Flare_Since => Flare_0_1),

      Feature_Direct_Attribute_Definition =>
        (Name        => new String'("direct attribute definition"),
         In_GNAT     => Experimental_Extension,
         Flare_Since => Flare_0_1),

      Feature_Expression_Default =>
        (Name        =>
           new String'("expression default for formal subprograms"),
         In_GNAT     => Core_Extension,
         Flare_Since => Flare_0_1),

      Feature_External_Initialization =>
        (Name        => new String'("External_Initialization aspect"),
         In_GNAT     => Experimental_Extension,
         Flare_Since => Flare_0_1),

      --  The Flare RFC does not list generalized finalization among the
      --  features of Flare 0.1, but the conformance testsuite marks it as
      --  such (tests/flare/control_flow/finalizable).

      Feature_Finalizable =>
        (Name        => new String'("aspect ""Finalizable"""),
         In_GNAT     => Core_Extension,
         Flare_Since => Flare_0_1),

      Feature_Finally_Statement =>
        (Name        => new String'("the finally construct"),
         In_GNAT     => Experimental_Extension,
         Flare_Since => Flare_0_1),

      Feature_First_Controlling_Parameter =>
        (Name        => new String'("'First_'Controlling_'Parameter"),
         In_GNAT     => Core_Extension,
         Flare_Since => Flare_0_1),

      Feature_Fixed_Lower_Bound =>
        (Name        => new String'("fixed-lower-bound array"),
         In_GNAT     => Core_Extension,
         Flare_Since => Flare_0_1),

      Feature_Goto_When =>
        (Name        => new String'("goto when statement"),
         In_GNAT     => Experimental_Extension,
         Flare_Since => Flare_0_1),

      Feature_Initialize_Aspect =>
        (Name        => new String'("aspect ""Initialize"""),
         In_GNAT     => Experimental_Extension,
         Flare_Since => Flare_0_1),

      Feature_Local_Declarations =>
        (Name        => new String'("declarations mixed with statements"),
         In_GNAT     => Core_Extension,
         Flare_Since => Flare_0_1),

      Feature_Mutably_Tagged =>
        (Name        => new String'("attribute size class"),
         In_GNAT     => Experimental_Extension,
         Flare_Since => Flare_0_1),

      Feature_Raise_When =>
        (Name        => new String'("raise when statement"),
         In_GNAT     => Experimental_Extension,
         Flare_Since => Flare_0_1),

      Feature_Return_When =>
        (Name        => new String'("return when statement"),
         In_GNAT     => Experimental_Extension,
         Flare_Since => Flare_0_1),

      Feature_String_Interpolation =>
        (Name        => new String'("interpolated string"),
         In_GNAT     => Core_Extension,
         Flare_Since => Flare_0_1),

      Feature_Structural_Instantiation =>
        (Name        => new String'(""),
         In_GNAT     => Experimental_Extension,
         Flare_Since => Flare_0_1),

      Feature_Super_Aspect =>
        (Name        => new String'("aspect ""Super"""),
         In_GNAT     => Experimental_Extension,
         Flare_Since => Flare_0_1),

      Feature_Super_Attribute =>
        (Name        => new String'("attribute ""Super"""),
         In_GNAT     => Experimental_Extension,
         Flare_Since => Flare_0_1),

      Feature_To_String =>
        (Name        => new String'("attribute ""To_String"""),
         In_GNAT     => Experimental_Extension,
         Flare_Since => Flare_0_1),

      Feature_Type_Inference =>
        (Name        => new String'("type inference of generic parameters"),
         In_GNAT     => Experimental_Extension,
         Flare_Since => Flare_0_1),

      --  Unsigned_Base_Range is the GNAT form of the range integer types
      --  covered by rfc-range-integer-types.

      Feature_Unsigned_Base_Range =>
        (Name        => new String'("'Unsigned_'Base_'Range"),
         In_GNAT     => Core_Extension,
         Flare_Since => Flare_0_1),

      --  GNAT language extensions that are not features of Flare

      --  ??? The two gates of case pattern matching are classified as core
      --  extensions because that is what the surrounding tests require. The
      --  feature is documented as an experimental extension, and the rest of
      --  the front end tests All_Extensions_Allowed for it.

      Feature_Case_Pattern_Box =>
        (Name        => new String'("identifier within box"),
         In_GNAT     => Core_Extension,
         Flare_Since => No_Flare),

      Feature_Case_Pattern_Is =>
        (Name        => new String'("IS following component association"),
         In_GNAT     => Core_Extension,
         Flare_Since => No_Flare),

      Feature_Constrained_Generic =>
        (Name        => new String'(""),
         In_GNAT     => Experimental_Extension,
         Flare_Since => No_Flare),

      Feature_Designated_Storage_Model =>
        (Name        => new String'("aspect ""Designated_Storage_Model"""),
         In_GNAT     => Experimental_Extension,
         Flare_Since => No_Flare),

      --  Feature_General_Case_Statement is the semantic side of case pattern
      --  matching, the one that allows a non-discrete selecting expression.
      --  The two parser gates above are separate entries because they are
      --  tested at a different extension level, see the comment there.

      Feature_General_Case_Statement =>
        (Name        => new String'(""),
         In_GNAT     => Experimental_Extension,
         Flare_Since => No_Flare),

      Feature_Implicit_With =>
        (Name        => new String'(""),
         In_GNAT     => Experimental_Extension,
         Flare_Since => No_Flare),

      Feature_Prefixed_View =>
        (Name        => new String'(""),
         In_GNAT     => Core_Extension,
         Flare_Since => No_Flare),

      Feature_Static_Intrinsic =>
        (Name        =>
           new String'("aspect ""Static"" on intrinsic function"),
         In_GNAT     => Core_Extension,
         Flare_Since => No_Flare),

      Feature_Storage_Model_Type =>
        (Name        => new String'("aspect ""Storage_Model_Type"""),
         In_GNAT     => Experimental_Extension,
         Flare_Since => No_Flare));

   function Is_Enabled_In_Mode
     (Feature  : Feature_Id;
      Ada_Mode : Ada_Version_Type;
      Flare    : Flare_Version_Type;
      Pedantic : Boolean) return Boolean
   is
     ((case Feature_Table (Feature).In_GNAT is
          when Not_A_GNAT_Extension   => False,
          when Core_Extension         => Ada_Mode >= Ada_With_Core_Extensions,
          when Experimental_Extension => Ada_Mode = Ada_With_All_Extensions)
      or else
        (Feature_Table (Feature).Flare_Since /= No_Flare
           and then Flare >= Feature_Table (Feature).Flare_Since
           and then (Feature_Table (Feature).In_GNAT /= Not_A_GNAT_Extension
                       or else Pedantic)));
   --  True if a unit compiled in the given language mode offers Feature,
   --  either because the GNAT extension level that enables it is in effect,
   --  or because the Flare version and mode offer it. A feature that no GNAT
   --  switch enables is not backward compatible with Ada, so Flare
   --  extensions mode does not offer it, pedantic Flare only. This is the
   --  one place the rule is written; the two functions below project it onto
   --  the unit being compiled and onto an already analyzed unit.

   function Is_Enabled (Feature : Feature_Id) return Boolean is
     (Is_Enabled_In_Mode
        (Feature, Ada_Version, Opt.Flare_Version, Opt.Flare_Pedantic));
   --  True if Feature is available in the unit being compiled, according to
   --  the configuration switches in effect.

   function Is_Enabled_In_Unit
     (Feature : Feature_Id;
      U       : Unit_Number_Type) return Boolean
   is
     (Is_Enabled_In_Mode
        (Feature,
         Lib.Unit_Ada_Version (U),
         Lib.Flare_Version (U),
         Lib.Flare_Pedantic (U)));
   --  True if Feature was available in unit U, according to the language mode
   --  recorded on it. This is what a cross-unit decision has to consult: by
   --  the time another unit is being compiled, the configuration switches
   --  describe that other unit rather than U. The Flare state of a unit is
   --  recorded when its own Flare pragma is seen and when its analysis
   --  completes, so U should be a unit that has been analyzed.

end Language_Features;
