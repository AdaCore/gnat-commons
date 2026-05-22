------------------------------------------------------------------------------
--                                                                          --
--                         GNAT COMPILER COMPONENTS                         --
--                                                                          --
--                        E X P _ P U T _ I M A G E                         --
--                                                                          --
--                                 S p e c                                  --
--                                                                          --
--             Copyright (C) 2020-2026, Free Software Foundation, Inc.      --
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

with Snames; use Snames;
with Types;  use Types;

package Exp_Put_Image is

   --  Routines to build Put_Image and To_String attribute expansions.
   --  See Ada.Strings.Text_Buffers.Utils and System.Put_Images for the
   --  run-time routines we generate calls to for Put_Image; see
   --  Ada.Strings.Text_Formatters for the formatter protocol used by
   --  To_String.

   --  For a call to T'Put_Image, if T is elementary we expand inline. For
   --  T'To_String we also generate a procedure for elementary types, so that
   --  the formatter is always reachable. If T is a tagged type, the attribute
   --  is a primitive procedure of T and dispatches in the class-wide case.
   --  For untagged composite types we generate a procedure the first time we
   --  see a call, and call it on subsequent calls (one copy per unit).

   subtype Image_Attribute_Id is Attribute_Id
     with Static_Predicate =>
       Image_Attribute_Id in Attribute_Put_Image | Attribute_To_String;
   --  The two "imaginal" attributes: those that convert a value to a text
   --  representation via a buffer.

   function Put_Image_Enabled (Typ : Entity_Id) return Boolean;
   --  True if the predefined Put_Image should be enabled for type T. Put_Image
   --  is always enabled if there is a user-specified one.

   function Has_To_String_Support (Typ : Entity_Id) return Boolean;
   --  True if Typ supports the To_String attribute: that is, if generating a
   --  To_String attribute reference for Typ is legal. Currently approximated
   --  as: the type is not declared in a predefined unit. The proper
   --  implementation will consult a flag set at freeze time when
   --  Ada_Version_Explicit = Ada_With_All_Extensions.

   function Type_Uses_Formatter (Typ : Entity_Id) return Boolean;
   --  True if Typ's own predefined To_String primitive (already built, or
   --  about to be built) uses Root_Formatter_Type'Class rather than
   --  Root_Buffer_Type'Class for its formatter formal: this is the
   --  dispatch-slot-conformance question, meaningful only for a tagged
   --  type's own fixed TSS_To_String primitive (see Exp_Put_Image body).
   --  Callers building a TAGGED type's own primitive (exp_ch3, at freeze
   --  time) use this to compute the Use_Formatter value below. It is NOT
   --  the right question for an on-demand helper built for a non-tagged
   --  type (elementary, array, untagged record): such a helper has no
   --  dispatch slot of its own and must instead match whatever profile
   --  its enclosing caller already committed to (see Use_Formatter).

   function Is_Formatter_Class_Type (Typ : Entity_Id) return Boolean;
   --  True if Typ (e.g. Etype of an already-resolved F actual/formal) is
   --  Root_Formatter_Type'Class, checked by name/scope rather than by
   --  comparing against Class_Wide_Type (RTE (RE_Root_Formatter_Type)),
   --  to avoid an unconditional load of Ada.Strings.Text_Formatters.

   function Build_Imaginal_Profile
     (Attr          : Image_Attribute_Id;
      Loc           : Source_Ptr;
      Typ           : Entity_Id;
      Use_Formatter : Boolean) return List_Id;
   --  Builds the parameter profile for Attr. For Attribute_Put_Image this is
   --  (S : in out Root_Buffer_Type'Class; V : Typ). For Attribute_To_String
   --  this is (F : in out Root_Formatter_Type'Class;
   --           S : in out Root_Buffer_Type'Class; V : Typ) when
   --  Use_Formatter, or (F : in out Root_Buffer_Type'Class; ...) otherwise.
   --  Use_Formatter is ignored for Attribute_Put_Image. Used for the tagged
   --  case to build the spec of the primitive operation.

   --  In the following Build_... routines, N is the attribute reference node,
   --  from which the procedure to call and the parameters to pass can be
   --  determined.

   function Build_Elementary_Put_Image_Call (N : Node_Id) return Node_Id;
   --  Builds a Put_Image call for an elementary type.

   procedure Build_Elementary_To_String_Procedure
     (Typ           : Entity_Id;
      Decl          : out Node_Id;
      Pnam          : out Entity_Id;
      Use_Formatter : Boolean);
   --  Builds a To_String procedure for an elementary type Typ. The generated
   --  body calls the appropriate formatter method (Put_Integer_N, Put_Float_N,
   --  Put_Boolean, etc.) on the formatter argument F. Typ has no dispatch
   --  slot of its own, so Use_Formatter must reflect whatever profile the
   --  enclosing caller (the attribute reference being expanded) already
   --  committed to, not any property of Typ itself.

   function Build_String_Put_Image_Call (N : Node_Id) return Node_Id;
   --  Builds a Put_Image call for a standard string type.

   function Build_String_To_String_Call (N : Node_Id) return Node_Id;
   --  Builds a To_String call for a standard string type: the procedure
   --  form T'To_String (F, S, V), where V is of a string type. Calls the
   --  formatter's Put, Wide_Put, or Wide_Wide_Put method directly on V,
   --  analogous to Build_String_Put_Image_Call.

   function Build_Protected_Put_Image_Call (N : Node_Id) return Node_Id;
   --  Builds a Put_Image call for a protected type.

   function Build_Task_Put_Image_Call (N : Node_Id) return Node_Id;
   --  Builds a Put_Image call for a task type.

   procedure Build_Task_To_String_Procedure
     (Typ           : Entity_Id;
      Decl          : out Node_Id;
      Pnam          : out Entity_Id;
      Use_Formatter : Boolean);
   --  Builds the default To_String TSS procedure for a task type. The
   --  generated body calls Open_Task, writes the task identity via Put,
   --  formats any discriminants, and calls Close. See Use_Formatter's
   --  doc on Build_Elementary_To_String_Procedure.

   --  The following routines build the imaginal procedure for composite types.
   --  Attr selects Put_Image or To_String. Typ is the base type to which the
   --  procedure applies. The returned results are the declaration and name
   --  (entity) of the procedure. Use_Formatter is ignored for Put_Image; for
   --  To_String, pass Type_Uses_Formatter (Typ) when Typ's own dispatch slot
   --  (or on-demand construction) is authoritative for this decision (e.g.
   --  a tagged type being frozen), or the enclosing caller's own
   --  already-decided value when Typ is a non-tagged type whose helper must
   --  conform to that caller (see Build_Elementary_To_String_Procedure).

   procedure Build_Array_Imaginal_Procedure
     (Attr          : Image_Attribute_Id;
      Typ           : Entity_Id;
      Decl          : out Node_Id;
      Pnam          : out Entity_Id;
      Use_Formatter : Boolean);

   procedure Build_Record_Imaginal_Procedure
     (Attr          : Image_Attribute_Id;
      Typ           : Entity_Id;
      Decl          : out Node_Id;
      Pnam          : out Entity_Id;
      Use_Formatter : Boolean);

   function Build_Unknown_Put_Image_Call (N : Node_Id) return Node_Id;
   --  Build a call to Put_Image_Unknown

   function Formatter_Type_Name (Typ : Entity_Id) return String_Id;
   --  Returns Fully_Qualified_Name_String (Typ), or a non-identifying
   --  placeholder if Global_Discard_Names or Discard_Names (Typ) is set.
   --  Used for every type-name string passed to a formatter or to
   --  Put_Image_Unknown, so that pragma Discard_Names suppresses these
   --  names the same way it already suppresses other name-dependent
   --  constructs (e.g. an enumeration type's 'Image).

   function Image_Must_Call_Put_Image (N : Node_Id) return Boolean;
   --  True if T'Image must be implemented by a call to T'Put_Image. N is the
   --  attribute reference to T'Image.

   function Build_Image_Call (N : Node_Id) return Node_Id;
   --  N is a call to T'[[Wide_]Wide_]Image, and this translates it into the
   --  appropriate code to call T'Put_Image into a buffer and then extract the
   --  [[wide] wide] string from the buffer. N must be wrapped in a transient
   --  scope before invoking the function because the buffer is controlled and
   --  the extraction is done on the secondary stack.

   function Build_To_String_Call (N : Node_Id) return Node_Id;
   --  N is a T'[[Wide_]Wide_]To_String attribute reference in function form.
   --  Generates sink and formatter declarations and a T'To_String procedure
   --  call inserted as actions on N, then returns a Get/Wide_Get/
   --  Wide_Wide_Get call to extract the result string. The caller is
   --  responsible for Rewrite and Analyze_And_Resolve.

   procedure Preload_Imaginal_Types (Compilation_Unit : Node_Id);
   --  Call RTE (RE_Root_Buffer_Type) if necessary, to load the packages
   --  involved in Put_Image and To_String. We need to do this explicitly,
   --  fairly early during compilation, because otherwise it happens during
   --  freezing, which triggers visibility bugs in generic instantiations.
   --  When Ada_Version_Explicit = Ada_With_All_Extensions, also calls
   --  RTE (RE_Root_Formatter_Type) to preload Ada.Strings.Text_Formatters.

end Exp_Put_Image;
