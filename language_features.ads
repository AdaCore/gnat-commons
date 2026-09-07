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
--  offers it, the Flare version it was introduced in, if any, and whether
--  pedantic Flare takes it away. Those three fields place a feature in one of
--  three categories:
--
--    * A GNAT extension that Flare does not include. It is enabled by -gnatX
--      or -gnatX0 and rejected in a Flare unit. The GNAT language extensions
--      sit at the top of the Ada version scale, above Ada 2022, so an
--      extension is a feature whose earliest Ada version is one of those two
--      levels.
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
--      Ada version the feature needs, since a pedantic unit may still turn
--      the GNAT extensions on, and an extension Flare must forbid has to stay
--      forbidden when it does.
--
--  A feature that every mode offers would need no gate at all, and one that
--  pedantic Flare both offers and takes away could never be written. The
--  descriptor rules both out.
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
      --  by Errout.Error_Msg_GNAT_Extension. It is the complete designation:
      --  a feature whose message used to name the offending pragma, aspect or
      --  attribute through a % insertion has its own entry here, so that no
      --  caller has to set Error_Msg_Name_1 beforehand. The text may still
      --  contain the ' escape, which protects a letter from being taken for
      --  the start of a reserved word. Left empty for a feature that is never
      --  diagnosed, only queried.

      Ada_Since : Ada_Version_Type;
      --  The earliest Ada version that offers the feature. The GNAT language
      --  extensions sit at the top of that scale, above Ada 2022, so
      --  Ada_With_Core_Extensions denotes a curated extension, enabled by
      --  -gnatX or -gnatX0, and Ada_With_All_Extensions an experimental one,
      --  enabled by -gnatX0 only. Ada_83 is for a capability every Ada mode
      --  offers, which is in the registry only because pedantic Flare takes
      --  it away.

      Flare_Since : Flare_Version_Type;
      --  The first Flare version the feature is part of, or No_Flare if the
      --  feature is not part of the Flare language at all

      Disabled_In_Pedantic_Flare : Boolean;
      --  True for a feature that pedantic Flare takes away. It is tested
      --  ahead of the two version axes, since no switch lifts it, and
      --  diagnosed on its own by Errout.Error_Msg_GNAT_Extension. Deliberately
      --  independent of Ada_Since: a pedantic unit may still turn the GNAT
      --  extensions on, and an extension Flare must forbid has to stay
      --  forbidden when it does.
   end record
     with Predicate =>
       (not Feature_Descriptor.Disabled_In_Pedantic_Flare
          or else Feature_Descriptor.Flare_Since = No_Flare)
       and then
       (Feature_Descriptor.Ada_Since /= Ada_83
          or else Feature_Descriptor.Disabled_In_Pedantic_Flare);
   --  A feature that pedantic Flare both offers and takes away could never be
   --  written, and one offered by Ada 83, and therefore by every Ada mode, is
   --  in the registry only because pedantic Flare takes it away.

   Feature_Table : constant array (Feature_Id) of Feature_Descriptor :=

     --  Features of the Flare language

     (Feature_At_Attribute =>
        (Name                       => new String'("attribute At"),
         Ada_Since                  => Ada_With_All_Extensions,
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
         Ada_Since                  => Ada_With_Core_Extensions,
         Flare_Since                => Flare_0_1,
         Disabled_In_Pedantic_Flare => False),

      Feature_Constructor_Make =>
        (Name                       => new String'("attribute ""Make"""),
         Ada_Since                  => Ada_With_All_Extensions,
         Flare_Since                => Flare_0_1,
         Disabled_In_Pedantic_Flare => False),

      Feature_Continue_Statement =>
        (Name                       => new String'("continue"),
         Ada_Since                  => Ada_With_All_Extensions,
         Flare_Since                => Flare_0_1,
         Disabled_In_Pedantic_Flare => False),

      Feature_Deep_Delta_Aggregate =>
        (Name                       => new String'("deep delta aggregate"),
         Ada_Since                  => Ada_With_Core_Extensions,
         Flare_Since                => Flare_0_1,
         Disabled_In_Pedantic_Flare => False),

      Feature_Default_Dispatching_Calls =>
        (Name                       =>
           new String'("pragma ""Default_Dispatching_Calls"""),
         Ada_Since                  => Ada_With_All_Extensions,
         Flare_Since                => Flare_0_1,
         Disabled_In_Pedantic_Flare => False),

      Feature_Direct_Attribute_Definition =>
        (Name                       =>
           new String'("direct attribute definition"),
         Ada_Since                  => Ada_With_All_Extensions,
         Flare_Since                => Flare_0_1,
         Disabled_In_Pedantic_Flare => False),

      Feature_Expression_Default =>
        (Name                       =>
           new String'("expression default for formal subprograms"),
         Ada_Since                  => Ada_With_Core_Extensions,
         Flare_Since                => Flare_0_1,
         Disabled_In_Pedantic_Flare => False),

      Feature_External_Initialization =>
        (Name                       =>
           new String'("External_Initialization aspect"),
         Ada_Since                  => Ada_With_All_Extensions,
         Flare_Since                => Flare_0_1,
         Disabled_In_Pedantic_Flare => False),

      --  The Flare RFC does not list generalized finalization among the
      --  features of Flare 0.1, but the conformance testsuite marks it as
      --  such (tests/flare/control_flow/finalizable).

      Feature_Finalizable =>
        (Name                       => new String'("aspect ""Finalizable"""),
         Ada_Since                  => Ada_With_Core_Extensions,
         Flare_Since                => Flare_0_1,
         Disabled_In_Pedantic_Flare => False),

      Feature_Finally_Statement =>
        (Name                       => new String'("the finally construct"),
         Ada_Since                  => Ada_With_All_Extensions,
         Flare_Since                => Flare_0_1,
         Disabled_In_Pedantic_Flare => False),

      Feature_First_Controlling_Parameter =>
        (Name                       =>
           new String'("'First_'Controlling_'Parameter"),
         Ada_Since                  => Ada_With_Core_Extensions,
         Flare_Since                => Flare_0_1,
         Disabled_In_Pedantic_Flare => False),

      Feature_Fixed_Lower_Bound =>
        (Name                       => new String'("fixed-lower-bound array"),
         Ada_Since                  => Ada_With_Core_Extensions,
         Flare_Since                => Flare_0_1,
         Disabled_In_Pedantic_Flare => False),

      Feature_Goto_When =>
        (Name                       => new String'("goto when statement"),
         Ada_Since                  => Ada_With_All_Extensions,
         Flare_Since                => Flare_0_1,
         Disabled_In_Pedantic_Flare => False),

      Feature_Initialize_Aspect =>
        (Name                       => new String'("aspect ""Initialize"""),
         Ada_Since                  => Ada_With_All_Extensions,
         Flare_Since                => Flare_0_1,
         Disabled_In_Pedantic_Flare => False),

      Feature_Local_Declarations =>
        (Name                       =>
           new String'("declarations mixed with statements"),
         Ada_Since                  => Ada_With_Core_Extensions,
         Flare_Since                => Flare_0_1,
         Disabled_In_Pedantic_Flare => False),

      Feature_Mutably_Tagged =>
        (Name                       => new String'("attribute size class"),
         Ada_Since                  => Ada_With_All_Extensions,
         Flare_Since                => Flare_0_1,
         Disabled_In_Pedantic_Flare => False),

      Feature_Raise_When =>
        (Name                       => new String'("raise when statement"),
         Ada_Since                  => Ada_With_All_Extensions,
         Flare_Since                => Flare_0_1,
         Disabled_In_Pedantic_Flare => False),

      Feature_Return_When =>
        (Name                       => new String'("return when statement"),
         Ada_Since                  => Ada_With_All_Extensions,
         Flare_Since                => Flare_0_1,
         Disabled_In_Pedantic_Flare => False),

      Feature_String_Interpolation =>
        (Name                       => new String'("interpolated string"),
         Ada_Since                  => Ada_With_Core_Extensions,
         Flare_Since                => Flare_0_1,
         Disabled_In_Pedantic_Flare => False),

      Feature_Structural_Instantiation =>
        (Name                       => new String'(""),
         Ada_Since                  => Ada_With_All_Extensions,
         Flare_Since                => Flare_0_1,
         Disabled_In_Pedantic_Flare => False),

      Feature_Super_Aspect =>
        (Name                       => new String'("aspect ""Super"""),
         Ada_Since                  => Ada_With_All_Extensions,
         Flare_Since                => Flare_0_1,
         Disabled_In_Pedantic_Flare => False),

      Feature_Super_Attribute =>
        (Name                       => new String'("attribute ""Super"""),
         Ada_Since                  => Ada_With_All_Extensions,
         Flare_Since                => Flare_0_1,
         Disabled_In_Pedantic_Flare => False),

      Feature_To_String =>
        (Name                       => new String'("attribute ""To_String"""),
         Ada_Since                  => Ada_With_All_Extensions,
         Flare_Since                => Flare_0_1,
         Disabled_In_Pedantic_Flare => False),

      Feature_Type_Inference =>
        (Name                       =>
           new String'("type inference of generic parameters"),
         Ada_Since                  => Ada_With_All_Extensions,
         Flare_Since                => Flare_0_1,
         Disabled_In_Pedantic_Flare => False),

      --  Unsigned_Base_Range is the GNAT form of the range integer types
      --  covered by rfc-range-integer-types.

      Feature_Unsigned_Base_Range =>
        (Name                       => new String'("'Unsigned_'Base_'Range"),
         Ada_Since                  => Ada_With_Core_Extensions,
         Flare_Since                => Flare_0_1,
         Disabled_In_Pedantic_Flare => False),

      --  GNAT language extensions that are not features of Flare

      --  ??? The two gates of case pattern matching are classified as core
      --  extensions because that is what the surrounding tests require. The
      --  feature is documented as an experimental extension, and the rest of
      --  the front end tests All_Extensions_Allowed for it.

      Feature_Case_Pattern_Box =>
        (Name                       => new String'("identifier within box"),
         Ada_Since                  => Ada_With_Core_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Case_Pattern_Is =>
        (Name                       =>
           new String'("IS following component association"),
         Ada_Since                  => Ada_With_Core_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Constrained_Generic =>
        (Name                       => new String'(""),
         Ada_Since                  => Ada_With_All_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Designated_Storage_Model =>
        (Name                       =>
           new String'("aspect ""Designated_Storage_Model"""),
         Ada_Since                  => Ada_With_All_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      --  Feature_General_Case_Statement is the semantic side of case pattern
      --  matching, the one that allows a non-discrete selecting expression.
      --  The two parser gates above are separate entries because they are
      --  tested at a different extension level, see the comment there.

      Feature_General_Case_Statement =>
        (Name                       => new String'(""),
         Ada_Since                  => Ada_With_All_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Implicit_With =>
        (Name                       => new String'(""),
         Ada_Since                  => Ada_With_All_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Prefixed_View =>
        (Name                       => new String'(""),
         Ada_Since                  => Ada_With_Core_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Static_Intrinsic =>
        (Name                       =>
           new String'("aspect ""Static"" on intrinsic function"),
         Ada_Since                  => Ada_With_Core_Extensions,
         Flare_Since                => No_Flare,
         Disabled_In_Pedantic_Flare => False),

      Feature_Storage_Model_Type =>
        (Name                       =>
           new String'("aspect ""Storage_Model_Type"""),
         Ada_Since                  => Ada_With_All_Extensions,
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
   --  its own by Errout.Error_Msg_GNAT_Extension.

   function Is_Disabled_By_Pedantic_Flare (Feature : Feature_Id) return Boolean
   is
     (Is_Disabled_By_Pedantic_Flare
        (Feature, Opt.Flare_Version, Opt.Flare_Pedantic));
   --  Same, for the unit being compiled

   function Is_Enabled_In_Mode
     (Feature  : Feature_Id;
      Ada_Mode : Ada_Version_Type;
      Flare    : Flare_Version_Type;
      Pedantic : Boolean) return Boolean
   is
     (not Is_Disabled_By_Pedantic_Flare (Feature, Flare, Pedantic)
      and then
        (Ada_Mode >= Feature_Table (Feature).Ada_Since
           or else
             (Feature_Table (Feature).Flare_Since /= No_Flare
                and then Flare >= Feature_Table (Feature).Flare_Since)));
   --  True if a unit compiled in the given language mode offers Feature,
   --  either because the Ada version that offers it is in effect, the GNAT
   --  extension levels being the top of that scale, or because the Flare
   --  version the unit requested offers it; and unless pedantic Flare takes
   --  it away. Note that the Flare axis needs the guard the Ada one does not:
   --  No_Flare stands both for a unit that is not a Flare unit and for a
   --  feature that is not part of Flare, and those two must not match.
   --  This is the one place the rule is written; the two functions below
   --  project it onto the unit being compiled and onto an already analyzed
   --  unit.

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
