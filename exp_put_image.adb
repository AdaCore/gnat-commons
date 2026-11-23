------------------------------------------------------------------------------
--                                                                          --
--                         GNAT COMPILER COMPONENTS                         --
--                                                                          --
--                        E X P _ P U T _ I M A G E                         --
--                                                                          --
--                                 B o d y                                  --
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

with Aspects;        use Aspects;
with Atree;          use Atree;
with Csets;          use Csets;
with Debug;          use Debug;
with Einfo.Entities; use Einfo.Entities;
with Einfo.Utils;    use Einfo.Utils;
with Exp_Disp;       use Exp_Disp;
with Exp_Tss;        use Exp_Tss;
with Exp_Util;       use Exp_Util;
with Language_Features; use Language_Features;
with Lib;            use Lib;
with Mutably_Tagged; use Mutably_Tagged;
with Namet;          use Namet;
with Nlists;         use Nlists;
with Nmake;          use Nmake;
with Opt;            use Opt;
with Output;         use Output;
with Rtsfind;        use Rtsfind;
with Sem_Aux;        use Sem_Aux;
with Sem_Ch13;       use Sem_Ch13;
with Sem_Util;       use Sem_Util;
with Sinfo.Nodes;    use Sinfo.Nodes;
with Sinfo.Utils;    use Sinfo.Utils;
with Stand;
with Errout;         use Errout;
with Stringt;        use Stringt;
with Urealp;         use Urealp;
with Tbuild;         use Tbuild;
with Ttypes;         use Ttypes;
with Uintp;          use Uintp;

package body Exp_Put_Image is

   -----------------------
   -- Local Subprograms --
   -----------------------

   procedure Build_Imaginal_Proc
     (Attr          : Image_Attribute_Id;
      Loc           : Source_Ptr;
      Typ           : Entity_Id;
      Decl          : out Node_Id;
      Pnam          : Entity_Id;
      Stms          : List_Id;
      Use_Formatter : Boolean);
   --  Build an array or record Put_Image or To_String procedure body. Attr
   --  selects the attribute kind; Stms is the list of statements for the body
   --  and Pnam is the name of the constructed procedure. Use_Formatter is
   --  passed on to Build_Imaginal_Profile (ignored for Put_Image).

   function Fixed_Point_Scale_Fits (U_Type : Entity_Id) return Boolean;
   --  Return True if U_Type's own Esize is exactly the size of some
   --  Put_Fixed_Point_N's Value formal (so that unchecked-converting a
   --  value of U_Type to that formal's type is size-safe) and the
   --  Small numerator and denominator of the fixed-point underlying
   --  type U_Type are within the bounds that Put_Fixed_Impl's calls to
   --  Image_Fixed and Fore_Fixed (see a-sttefo.adb), over the full
   --  range of that same integer type, can handle without overflowing:
   --  the same numerator/denominator bounds Exp_Imgv and the 'Fore
   --  attribute's expansion use to pick their own fast integer-
   --  arithmetic path, since Image_Fixed and Fore_Fixed are the same
   --  routines either way. Returns False for pathological types whose
   --  small has components outside those bounds, or whose Esize
   --  (typically via an explicit Size clause) does not exactly match
   --  one of Put_Fixed_Point_N's Value formals; Has_To_String_Support
   --  uses this to fall back to Put_Image silently for such types.

   function Float_Size_Fits (U_Type : Entity_Id) return Boolean;
   --  Return True if the floating-point underlying type U_Type's size is
   --  no wider than 64 bits, i.e. it is handled by one of
   --  Put_Float_32/Put_Float_64 (each a fixed-width IEEE type,
   --  independent of the target's own Standard_Float/Standard_Long_Float
   --  sizes). Returns False for extended or quad float types; even on a
   --  target where Standard_Long_Float itself is wider than 64 bits (an
   --  80-bit extended or 128-bit quad long float), Has_To_String_Support
   --  uses this to fall back to Put_Image silently for such types.

   function Integer_Size_Fits (U_Type : Entity_Id) return Boolean;
   --  Return True if the true minimum size of signed or modular integer
   --  underlying type U_Type (per Minimum_Size, which reflects the type's
   --  declared range independently of any Esize/RM_Size inflated by an
   --  explicit Size clause) is no wider than 128 bits, i.e. it is handled
   --  by one of Put_Integer_8/16/32/64/128 or
   --  Put_Unsigned_8/16/32/64/128, whose Interfaces.Integer_N/Unsigned_N
   --  formal types have that fixed width regardless of the target's own
   --  Standard integer sizes. Has_To_String_Support uses this to fall
   --  back to Put_Image silently for such types.

   function Make_Put_Image_Name
     (Loc : Source_Ptr; Typ : Entity_Id) return Entity_Id;
   --  Return the entity that identifies the Put_Image subprogram for Typ. This
   --  procedure deals with the difference between tagged types (where a single
   --  subprogram associated with the type is generated) and all other cases
   --  (where a subprogram is generated at the point of the attribute
   --  reference). The Loc parameter is used as the Sloc of the created entity.

   function Make_To_String_Name
     (Loc : Source_Ptr; Typ : Entity_Id) return Entity_Id;
   --  Analogous to Make_Put_Image_Name but for the To_String TSS

   function Put_Image_Base_Type (E : Entity_Id) return Entity_Id;
   --  For an array type whose first subtype is constrained, return
   --  the first subtype. For the internal representation type corresponding
   --  to a mutably tagged type, return the mutably tagged type. Otherwise,
   --  return the base type. Similar to Exp_Strm.Stream_Base_Type.

   procedure Put_Specific_Type_Name_Qualifier
              (Loc               : Source_Ptr;
               Stms              : List_Id;
               Tagged_Obj        : Node_Id;
               Buffer_Name       : Node_Id;
               Is_Interface_Type : Boolean);
   --  Append to the given statement list calls to add into the
   --  buffer the name of the given object's tag and then a "'".

   function Put_String_Exp_To_Buffer
     (Loc         : Source_Ptr;
      String_Exp  : Node_Id;
      Buffer_Name : Node_Id;
      Wide_Wide   : Boolean := False) return Node_Id;
   --  Generate a call to evaluate a String (or Wide_Wide_String, depending
   --  on the Wide_Wide Boolean parameter) expression and output it into
   --  the buffer.

   function To_Upper (S : String) return String;
   --  Same as Ada.Characters.Handling.To_Upper, but withing
   --  Ada.Characters.Handling seems to cause mailserver problems.

   ------------------------------------
   -- Build_Array_Imaginal_Procedure --
   ------------------------------------

   procedure Build_Array_Imaginal_Procedure
     (Attr          : Image_Attribute_Id;
      Typ           : Entity_Id;
      Decl          : out Node_Id;
      Pnam          : out Entity_Id;
      Use_Formatter : Boolean)
   is
      Loc  : constant Source_Ptr := Sloc (Typ);

      --  True when at least one index dimension has an enumeration type
      --  (To_String path only). Controls the single choice, made once for
      --  the whole array, between List_Components and
      --  List_Indexed_Components. Each dimension's own separator
      --  behavior is decided independently in Wrap_In_Loop, via its own
      --  Is_Enumeration_Type check on that dimension's index subtype.
      --  Set after Indices is populated in the body.

      Any_Enum_Indexed : Boolean := False;

      Ndim : constant Pos := Number_Dimensions (Typ);

      Indices : array (1 .. Ndim) of Entity_Id;
      --  Populated in the body, before Wrap_In_Loop's first call, by
      --  the "Get the Indices" step below.

      function Wrap_In_Loop
        (Stms : List_Id;
         Dim : Pos;
         Index_Subtype : Entity_Id;
         Between_Proc : RE_Id) return Node_Id;
      --  Wrap Stms in a loop and if statement of the form:
      --
      --     if V'First (Dim) <= V'Last (Dim) then -- nonempty range?
      --        declare
      --           LDim : Index_Type_For_Dim := V'First (Dim);
      --        begin
      --           loop
      --              Stms;
      --              exit when LDim = V'Last (Dim);
      --              Between_Proc (S);
      --              LDim := Index_Type_For_Dim'Succ (LDim);
      --           end loop;
      --        end;
      --     end if;
      --
      --  This is called once per dimension, from inner to outer.

      function Wrap_In_Loop
        (Stms : List_Id;
         Dim : Pos;
         Index_Subtype : Entity_Id;
         Between_Proc : RE_Id) return Node_Id
      is
         Is_Enum_Dim : constant Boolean :=
           Is_Enumeration_Type (Base_Type (Index_Subtype));
         --  Whether this specific dimension is enumeration-indexed.
         --  Passed to List_Last as the Named actual below, so that the
         --  separator decision is made per dimension instead of relying
         --  on formatter-side state that a multidimensional array (with
         --  a mix of indexed and plain dimensions) or a nested indexed
         --  array could not track correctly.

         function Build_Content_Cond (From_Dim : Pos) return Node_Id;
         --  A boolean expression, true when dimensions From_Dim .. Ndim,
         --  taken together, produce visible To_String output for any
         --  valid choice of indices at those dimensions. An
         --  enumeration-indexed dimension's own index value is always
         --  shown once it has at least one element, regardless of what
         --  is nested inside it, so only its own range matters there; a
         --  non-enumeration-indexed dimension contributes nothing of
         --  its own, so its range has to be combined with the same
         --  test applied to whatever is nested inside it.

         function Build_Content_Cond (From_Dim : Pos) return Node_Id is
            Own_Nonempty : constant Node_Id :=
              Make_Op_Le (Loc,
                Left_Opnd  =>
                  Make_Attribute_Reference (Loc,
                    Prefix         => Make_Identifier (Loc, Name_V),
                    Attribute_Name => Name_First,
                    Expressions    => New_List (
                      Make_Integer_Literal (Loc, From_Dim))),
                Right_Opnd =>
                  Make_Attribute_Reference (Loc,
                    Prefix         => Make_Identifier (Loc, Name_V),
                    Attribute_Name => Name_Last,
                    Expressions    => New_List (
                      Make_Integer_Literal (Loc, From_Dim))));
         begin
            if From_Dim = Ndim
              or else Is_Enumeration_Type (Base_Type (Indices (From_Dim)))
            then
               return Own_Nonempty;
            else
               return
                 Make_And_Then (Loc,
                   Left_Opnd  => Own_Nonempty,
                   Right_Opnd => Build_Content_Cond (From_Dim + 1));
            end if;
         end Build_Content_Cond;

         Index : constant Entity_Id :=
           Make_Defining_Identifier
             (Loc, Chars => New_External_Name ('L', Dim));
         Decl : constant Node_Id :=
           Make_Object_Declaration (Loc,
             Defining_Identifier => Index,
             Object_Definition =>
               New_Occurrence_Of (Index_Subtype, Loc),
             Expression =>
               Make_Attribute_Reference (Loc,
                 Prefix         => Make_Identifier (Loc, Name_V),
                 Attribute_Name => Name_First,
                 Expressions => New_List (
                   Make_Integer_Literal (Loc, Dim))));
         Loop_Stm : constant Node_Id :=
           Make_Implicit_Loop_Statement (Typ, Statements => Stms);
         Exit_Stm : constant Node_Id :=
           Make_Exit_Statement (Loc,
             Condition =>
               Make_Op_Eq (Loc,
                 Left_Opnd => New_Occurrence_Of (Index, Loc),
                 Right_Opnd =>
                   Make_Attribute_Reference (Loc,
                     Prefix         =>
                       Make_Identifier (Loc, Name_V),
                     Attribute_Name => Name_Last,
                     Expressions => New_List (
                       Make_Integer_Literal (Loc, Dim)))));
         Increment : constant Node_Id :=
           Make_Increment (Loc, Index, Index_Subtype);
         Block : constant Node_Id :=
           Make_Block_Statement (Loc,
             Declarations               => New_List (Decl),
             Handled_Statement_Sequence =>
               Make_Handled_Sequence_Of_Statements (Loc,
                 Statements => New_List (Loop_Stm)));
      begin
         --  The statements below modify Stms in place -- the list passed
         --  in by the caller, which Loop_Stm above already uses as its
         --  own body.

         --  For To_String, if this dimension is enumeration-indexed and
         --  a dimension nested inside it (Stms's sole element so far) can
         --  turn out empty, replace that content with a runtime choice:
         --  the nested content when it has something to show, or else a
         --  single List_First (Dim + 1) call, which, following this
         --  dimension's own List_Last (Named => True) below, opens (and,
         --  once some later List_First or the final Close runs, closes)
         --  an empty nested value on its own.

         if Attr /= Attribute_Put_Image
           and then Dim < Ndim
           and then Is_Enum_Dim
         then
            declare
               Nested_Stmt : constant Node_Id := Remove_Head (Stms);
               Fallback    : constant Node_Id :=
                 Make_Procedure_Call_Statement (Loc,
                   Name                   =>
                     New_Occurrence_Of (RTE (RE_List_First), Loc),
                   Parameter_Associations => New_List (
                     Make_Identifier (Loc, Name_F),
                     Make_Identifier (Loc, Name_S),
                     Make_Integer_Literal (Loc, Dim + 1),
                     New_Occurrence_Of
                       (RTE (RE_Default_Parameters), Loc)));
            begin
               Append_To (Stms,
                 Make_If_Statement (Loc,
                   Condition       => Build_Content_Cond (Dim + 1),
                   Then_Statements => New_List (Nested_Stmt),
                   Else_Statements => New_List (Fallback)));
            end;
         end if;

         if Attr = Attribute_Put_Image then
            declare
               Between : constant Node_Id :=
                 Make_Procedure_Call_Statement (Loc,
                   Name =>
                     New_Occurrence_Of (RTE (Between_Proc), Loc),
                   Parameter_Associations => New_List
                     (Make_Identifier (Loc, Name_S)));
            begin
               Append_To (Stms, Exit_Stm);
               Append_To (Stms, Between);
               Append_To (Stms, Increment);
            end;
         else
            --  To_String: call List_First before each element and List_Last
            --  after. The formatter uses these to track separators.

            declare
               List_First_Call : constant Node_Id :=
                 Make_Procedure_Call_Statement (Loc,
                   Name =>
                     New_Occurrence_Of (RTE (RE_List_First), Loc),
                   Parameter_Associations => New_List (
                     Make_Identifier (Loc, Name_F),
                     Make_Identifier (Loc, Name_S),
                     Make_Integer_Literal (Loc, Dim),
                     New_Occurrence_Of
                       (RTE (RE_Default_Parameters), Loc)));
               List_Last_Call : constant Node_Id :=
                 Make_Procedure_Call_Statement (Loc,
                   Name =>
                     New_Occurrence_Of (RTE (RE_List_Last), Loc),
                   Parameter_Associations => New_List (
                     Make_Identifier (Loc, Name_F),
                     Make_Identifier (Loc, Name_S),
                     Make_Integer_Literal (Loc, Dim),
                     New_Occurrence_Of
                       (Stand.Boolean_Literals (Is_Enum_Dim), Loc),
                     New_Occurrence_Of
                       (RTE (RE_Default_Parameters), Loc)));
            begin
               --  For enumeration-indexed arrays, emit the index value
               --  via To_String between List_First and the element call,
               --  with List_Last between the index and the element. This
               --  lets the formatter emit a separator (e.g. " => ") in
               --  List_Last after the index key and before the element value.
               --  For plain (non-indexed) arrays, List_Last follows the
               --  element as usual.

               if Is_Enum_Dim then
                  Prepend_To (Stms, List_Last_Call);
                  Prepend_To (Stms,
                    Make_Attribute_Reference (Loc,
                      Prefix         =>
                        New_Occurrence_Of
                          (Put_Image_Base_Type (Index_Subtype), Loc),
                      Attribute_Name => Name_To_String,
                      Expressions    => New_List (
                        Make_Identifier (Loc, Name_F),
                        Make_Identifier (Loc, Name_S),
                        New_Occurrence_Of (Index, Loc))));
                  Prepend_To (Stms, List_First_Call);
               else
                  Prepend_To (Stms, List_First_Call);
                  Append_To (Stms, List_Last_Call);
               end if;
               Append_To (Stms, Exit_Stm);
               Append_To (Stms, Increment);
            end;
         end if;

         return
           Make_If_Statement (Loc,
             Condition =>
               (if Attr = Attribute_Put_Image then
                  Make_Op_Le (Loc,
                    Left_Opnd  =>
                      Make_Attribute_Reference (Loc,
                        Prefix => Make_Identifier (Loc, Name_V),
                        Attribute_Name => Name_First,
                        Expressions => New_List (
                          Make_Integer_Literal (Loc, Dim))),
                    Right_Opnd =>
                      Make_Attribute_Reference (Loc,
                        Prefix => Make_Identifier (Loc, Name_V),
                        Attribute_Name => Name_Last,
                        Expressions => New_List (
                          Make_Integer_Literal (Loc, Dim))))
                else
                  Build_Content_Cond (Dim)),
             Then_Statements => New_List (Block));
      end Wrap_In_Loop;

      Ctyp : constant Entity_Id  := Component_Type (Typ);

      Stms        : List_Id := New_List;
      Exl         : constant List_Id := New_List;
      PI_Entity   : Entity_Id;

   --  Start of processing for Build_Array_Imaginal_Procedure

   begin
      Pnam :=
        Make_Defining_Identifier (Loc,
          Chars => Make_TSS_Name_Local
                     (Typ, (if Attr = Attribute_Put_Image
                            then TSS_Put_Image
                            else TSS_To_String)));

      if Attr = Attribute_To_String
        and then not (Use_Formatter and then Put_Image_Enabled (Typ))
      then

         --  Non-extension units: delegate to Put_Image, dropping the
         --  formatter argument, matching the record fallback in
         --  Build_Record_Imaginal_Procedure.Build_Fallback_Body.

         Append_To (Stms,
           Make_Attribute_Reference (Loc,
             Prefix         => New_Occurrence_Of (Typ, Loc),
             Attribute_Name => Name_Put_Image,
             Expressions    => New_List (
               Make_Identifier (Loc, Name_S),
               Make_Identifier (Loc, Name_V))));

         Build_Imaginal_Proc (Attr, Loc, Typ, Decl, Pnam, Stms, Use_Formatter);
         return;
      end if;

      --  Get the Indices

      declare
         Index_Subtype : Node_Id := First_Index (Typ);
      begin
         for Dim in 1 .. Ndim loop
            Indices (Dim) := Etype (Index_Subtype);
            Next_Index (Index_Subtype);
         end loop;
         pragma Assert (No (Index_Subtype));
      end;

      if Attr = Attribute_To_String then
         for Dim in 1 .. Ndim loop
            if Is_Enumeration_Type (Base_Type (Indices (Dim))) then
               Any_Enum_Indexed := True;
               exit;
            end if;
         end loop;
      end if;

      --  Build the inner attribute call

      for Dim in 1 .. Ndim loop
         Append_To (Exl, Make_Identifier (Loc, New_External_Name ('L', Dim)));
      end loop;

      declare
         Ctype_For_Call : constant Entity_Id := Put_Image_Base_Type (Ctyp);
         Indexed_Comp   : constant Node_Id :=
           Make_Indexed_Component (Loc,
             Prefix      => Make_Identifier (Loc, Name_V),
             Expressions => Exl);
      begin
         if Attr = Attribute_Put_Image then
            if Is_Mutably_Tagged_Type (Ctype_For_Call) then
               pragma Assert
                 (not Is_Mutably_Tagged_Type (Component_Type (Typ)));

               Make_Mutably_Tagged_Conversion (Indexed_Comp,
                                               Typ => Ctype_For_Call);

               pragma Assert (Is_Mutably_Tagged_Type (Etype (Indexed_Comp)));

               Put_Specific_Type_Name_Qualifier (Loc,
                  Stms              => Stms,
                  Tagged_Obj        => Indexed_Comp,
                  Buffer_Name       => Make_Identifier (Loc, Name_S),
                  Is_Interface_Type => False);
            end if;

            Append_To (Stms,
              Make_Attribute_Reference (Loc,
                Prefix => New_Occurrence_Of (Ctype_For_Call, Loc),
                Attribute_Name => Name_Put_Image,
                Expressions => New_List (
                  Make_Identifier (Loc, Name_S),
                  Indexed_Comp)));

         else
            --  To_String path: same fallback logic as Append_Component_Attr.
            --  Unlike the Put_Image branch above, a mutably tagged
            --  Ctype_For_Call needs no special case: the call below
            --  already dispatches on the component's actual tag.

            if Has_To_String_Support (Ctype_For_Call) then
               Append_To (Stms,
                 Make_Attribute_Reference (Loc,
                   Prefix         =>
                     New_Occurrence_Of (Ctype_For_Call, Loc),
                   Attribute_Name => Name_To_String,
                   Expressions    => New_List (
                     Make_Identifier (Loc, Name_F),
                     Make_Identifier (Loc, Name_S),
                     Indexed_Comp)));

            else
               --  Component type does not yet support To_String
               --  (e.g., predefined unit without extensions).
               --  Fall back to Put_Image.

               Append_To (Stms,
                 Make_Attribute_Reference (Loc,
                   Prefix         =>
                     New_Occurrence_Of (Ctype_For_Call, Loc),
                   Attribute_Name => Name_Put_Image,
                   Expressions    => New_List (
                     Make_Identifier (Loc, Name_S),
                     Indexed_Comp)));
            end if;
         end if;
      end;

      --  The corresponding attribute for the component type of the array might
      --  be user-defined, and frozen after the array type. In that case,
      --  freeze the attribute of the component type, whose declaration could
      --  not generate any additional freezing actions in any case.

      PI_Entity := TSS (Base_Type (Ctyp),
                        (if Attr = Attribute_Put_Image
                         then TSS_Put_Image
                         else TSS_To_String));

      if Present (PI_Entity) and then not Is_Frozen (PI_Entity) then
         Set_Is_Frozen (PI_Entity);
      end if;

      --  Loop through the dimensions, innermost first, generating a loop for
      --  each dimension.

      for Dim in reverse 1 .. Ndim loop
         declare
            New_Stms : constant List_Id := New_List;
            Between_Proc : RE_Id;
         begin
            if Attr = Attribute_Put_Image then
               --  For a one-dimensional array of elementary type, use
               --  RE_Simple_Array_Between. The same applies to the last
               --  dimension of a multidimensional array.

               if Is_Elementary_Type (Ctyp) and then Dim = Ndim then
                  Between_Proc := RE_Simple_Array_Between;
               else
                  Between_Proc := RE_Array_Between;
               end if;

               Append_To (New_Stms,
                 Make_Procedure_Call_Statement (Loc,
                   Name => New_Occurrence_Of (RTE (RE_Array_Before), Loc),
                   Parameter_Associations => New_List
                     (Make_Identifier (Loc, Name_S))));

               Append_To
                 (New_Stms,
                  Wrap_In_Loop (Stms, Dim, Indices (Dim), Between_Proc));

               Append_To (New_Stms,
                 Make_Procedure_Call_Statement (Loc,
                   Name => New_Occurrence_Of (RTE (RE_Array_After), Loc),
                   Parameter_Associations => New_List
                     (Make_Identifier (Loc, Name_S))));

            else
               --  To_String: no per-dimension Open/Close brackets.
               --  Open_Array and Close are added once outside this loop.
               --  Wrap_In_Loop emits List_First/List_Last per element.

               Append_To
                 (New_Stms,
                  Wrap_In_Loop
                    (Stms, Dim, Indices (Dim), RE_Simple_Array_Between));
               --  Between_Proc value is not used for Attribute_To_String
            end if;

            Stms := New_Stms;
         end;
      end loop;

      --  For To_String, wrap the entire body with Open_Array and Close

      if Attr = Attribute_To_String then
         declare
            Type_Name : constant String_Id := Formatter_Type_Name (Typ);
         begin
            Prepend_To (Stms,
              Make_Procedure_Call_Statement (Loc,
                Name => New_Occurrence_Of
                          (RTE (if Any_Enum_Indexed
                                then RE_List_Indexed_Components
                                else RE_List_Components), Loc),
                Parameter_Associations => New_List (
                  Make_Identifier (Loc, Name_F),
                  Make_Identifier (Loc, Name_S),
                  New_Occurrence_Of
                    (RTE (RE_Default_Parameters), Loc))));

            Prepend_To (Stms,
              Make_Procedure_Call_Statement (Loc,
                Name => New_Occurrence_Of (RTE (RE_Open_Array), Loc),
                Parameter_Associations => New_List (
                  Make_Identifier (Loc, Name_F),
                  Make_Identifier (Loc, Name_S),
                  Make_String_Literal (Loc, Type_Name),
                  New_Occurrence_Of
                    (RTE (RE_Default_Parameters), Loc))));

            Append_To (Stms,
              Make_Procedure_Call_Statement (Loc,
                Name => New_Occurrence_Of (RTE (RE_Close), Loc),
                Parameter_Associations => New_List (
                  Make_Identifier (Loc, Name_F),
                  Make_Identifier (Loc, Name_S))));
         end;
      end if;

      Build_Imaginal_Proc (Attr, Loc, Typ, Decl, Pnam, Stms, Use_Formatter);
   end Build_Array_Imaginal_Procedure;

   -------------------------------------
   -- Build_Elementary_Put_Image_Call --
   -------------------------------------

   function Build_Elementary_Put_Image_Call (N : Node_Id) return Node_Id is
      Loc     : constant Source_Ptr := Sloc (N);
      P_Type  : constant Entity_Id  := Entity (Prefix (N));
      U_Type  : constant Entity_Id  := Underlying_Type (P_Type);
      Sink    : constant Node_Id    := First (Expressions (N));
      Item    : constant Node_Id    := Next (Sink);
      P_Size  : constant Uint       := Esize (U_Type);
      Lib_RE  : RE_Id;

   begin
      if Is_Signed_Integer_Type (U_Type) then
         if P_Size <= Standard_Integer_Size then
            Lib_RE := RE_Put_Image_Integer;
         elsif P_Size <= Standard_Long_Long_Integer_Size then
            Lib_RE := RE_Put_Image_Long_Long_Integer;
         else
            pragma Assert (P_Size <= Standard_Long_Long_Long_Integer_Size);
            Lib_RE := RE_Put_Image_Long_Long_Long_Integer;
         end if;

      elsif Is_Modular_Integer_Type (U_Type) then
         if P_Size <= Standard_Integer_Size then -- Yes, Integer
            Lib_RE := RE_Put_Image_Unsigned;
         elsif P_Size <= Standard_Long_Long_Integer_Size then
            Lib_RE := RE_Put_Image_Long_Long_Unsigned;
         else
            pragma Assert (P_Size <= Standard_Long_Long_Long_Integer_Size);
            Lib_RE := RE_Put_Image_Long_Long_Long_Unsigned;
         end if;

      elsif Is_Access_Type (U_Type) then
         if Is_Access_Protected_Subprogram_Type (Base_Type (U_Type)) then
            Lib_RE := RE_Put_Image_Access_Prot_Subp;
         elsif Is_Access_Subprogram_Type (Base_Type (U_Type)) then
            Lib_RE := RE_Put_Image_Access_Subp;
         elsif Is_Extended_Access_Type (Base_Type (U_Type)) then
            pragma Assert (No (P_Size));
            Lib_RE := RE_Put_Image_Extended_Access_Pointer;
         elsif P_Size = System_Address_Size then
            Lib_RE := RE_Put_Image_Thin_Pointer;
         else
            pragma Assert (P_Size = 2 * System_Address_Size);
            Lib_RE := RE_Put_Image_Fat_Pointer;
         end if;

      else
         pragma Assert
           (Is_Enumeration_Type (U_Type) or else Is_Real_Type (U_Type));

         --  For other elementary types, generate:
         --
         --     Wide_Wide_Put (Root_Buffer_Type'Class (Sink),
         --       U_Type'Wide_Wide_Image (Item));
         --
         --  It would be more elegant to do it the other way around (define
         --  '[[Wide_]Wide_]Image in terms of 'Put_Image). But this is easier
         --  to implement, because we already have support for
         --  'Wide_Wide_Image. Furthermore, we don't want to remove the
         --  existing support for '[[Wide_]Wide_]Image, because we don't
         --  currently plan to support 'Put_Image on restricted runtimes.

         --  We can't do this:
         --
         --     Put_UTF_8 (Sink, U_Type'Image (Item));
         --
         --  because we need to generate UTF-8, but 'Image for enumeration
         --  types uses the character encoding of the source file.
         --
         --  Note that this is putting a leading space for reals.

         declare
            Image : constant Node_Id :=
              Make_Attribute_Reference (Loc,
                Prefix => New_Occurrence_Of (U_Type, Loc),
                Attribute_Name => Name_Wide_Wide_Image,
                Expressions => New_List (Relocate_Node (Item)));
            Sink_Exp : constant Node_Id :=
              Make_Type_Conversion (Loc,
                Subtype_Mark =>
                  New_Occurrence_Of
                    (Class_Wide_Type (RTE (RE_Root_Buffer_Type)), Loc),
                Expression   => Relocate_Node (Sink));
            Put_Call : constant Node_Id :=
              Make_Procedure_Call_Statement (Loc,
                Name =>
                  New_Occurrence_Of (RTE (RE_Wide_Wide_Put), Loc),
                Parameter_Associations => New_List
                  (Sink_Exp, Image));
         begin
            --  We have built a dispatching call to handle calls to
            --  descendants (since they are not available through rtsfind).
            --  Further details available in the body of
            --  Put_String_Exp_To_Buffer.

            return Put_Call;
         end;
      end if;

      --  Unchecked-convert parameter to the required type (i.e. the type of
      --  the corresponding parameter), and call the appropriate routine.
      --  We could use a normal type conversion for scalars, but the
      --  "unchecked" is needed for access and private types.

      declare
         Libent : constant Entity_Id := RTE (Lib_RE);
      begin
         return
           Make_Procedure_Call_Statement (Loc,
             Name => New_Occurrence_Of (Libent, Loc),
             Parameter_Associations => New_List (
               Relocate_Node (Sink),
               Unchecked_Convert_To
                (Etype (Next_Formal (First_Formal (Libent))),
                 Relocate_Node (Item))));
      end;
   end Build_Elementary_Put_Image_Call;

   ----------------------------
   -- Fixed_Point_Scale_Fits --
   ----------------------------

   function Fixed_Point_Scale_Fits (U_Type : Entity_Id) return Boolean is
      Num : constant Uint := Norm_Num (Small_Value (U_Type));
      Den : constant Uint := Norm_Den (Small_Value (U_Type));
      Max : constant Uint := UI_Max (Num, Den);
      Min : constant Uint := UI_Min (Num, Den);
      Siz : constant Uint := Esize (U_Type);
   begin
      --  The caller picks Put_Fixed_Point_N by Siz alone (<= 8/16/32/64,
      --  else 128) and unchecked-converts V directly to that
      --  procedure's own Value formal, which is exactly 8/16/32/64/128
      --  bits wide. That conversion is only size-safe when Siz exactly
      --  matches one of those widths: an explicit Size clause can
      --  otherwise leave Siz strictly between two of them (e.g. 96), in
      --  which case no Put_Fixed_Point_N's formal is the same size as
      --  U_Type, however large or small its Small's numerator and
      --  denominator are.

      if Siz /= 8 and then Siz /= 16 and then Siz /= 32
        and then Siz /= 64 and then Siz /= 128
      then
         return False;
      end if;

      --  8- and 16-bit types widen to Integer_32 in Put_Fixed_Impl (see
      --  Put_Fixed_Point_8/16 in a-sttefo.adb), hence the shared Siz <=
      --  32 case below rather than a separate one for each. Each case
      --  checks only the bound for the Put_Fixed_Point_N that the
      --  caller (which picks by Esize alone, independently of this
      --  function) will actually call: unlike Exp_Imgv's and 'Fore's
      --  analogous checks, which pick their own RE_Id as part of the
      --  same condition, falling through to a wider (and looser) case
      --  here would accept Num/Den the caller's actual, narrower
      --  choice of integer type cannot handle.

      --  Max is strictly less than 2**(Siz - 1), not merely bounded by
      --  it: Scale_Numerator/Scale_Denominator reach the runtime as
      --  signed Siz-bit values, and a magnitude of exactly 2**(Siz - 1)
      --  is only representable as the signed minimum, whose negation
      --  (performed on both when converting to Image_Fixed/Fore_Fixed's
      --  own negative canonical form; see a-sttefo.adb) overflows.

      if Siz <= 32 then
         return
           Max < Uint_2 ** 31
             and then (Min = Uint_1
                        or else (Num < Den and then Den <= Uint_2 ** 27)
                        or else (Den < Num and then Num <= Uint_2 ** 25));

      elsif Siz <= 64 then
         return
           Max < Uint_2 ** 63
             and then (Min = Uint_1
                        or else (Num < Den and then Den <= Uint_2 ** 59)
                        or else (Den < Num and then Num <= Uint_2 ** 53));

      else
         return
           System_Max_Integer_Size = 128
             and then Max < Uint_2 ** 127
             and then (Min = Uint_1
                        or else (Num < Den and then Den <= Uint_2 ** 123)
                        or else (Den < Num and then Num <= Uint_2 ** 122));
      end if;
   end Fixed_Point_Scale_Fits;

   ---------------------
   -- Float_Size_Fits --
   ---------------------

   function Float_Size_Fits (U_Type : Entity_Id) return Boolean is
   begin
      return Esize (U_Type) <= 64;
   end Float_Size_Fits;

   -----------------------
   -- Integer_Size_Fits --
   -----------------------

   function Integer_Size_Fits (U_Type : Entity_Id) return Boolean is
   begin
      return Minimum_Size (U_Type) in 0 .. 128;
   end Integer_Size_Fits;

   ------------------------------------------
   -- Build_Elementary_To_String_Procedure --
   ------------------------------------------

   procedure Build_Elementary_To_String_Procedure
     (Typ           : Entity_Id;
      Decl          : out Node_Id;
      Pnam          : out Entity_Id;
      Use_Formatter : Boolean)
   is
      Loc    : constant Source_Ptr := Sloc (Typ);
      Btyp   : constant Entity_Id  := Base_Type (Typ);
      U_Type : constant Entity_Id  := Underlying_Type (Btyp);
      P_Size : constant Uint       := Esize (U_Type);

      Type_Name : constant String_Id := Formatter_Type_Name (Btyp);

      Stms : constant List_Id := New_List;

      function Item_Formal (E : Entity_Id) return Entity_Id is
        (Next_Formal (Next_Formal (Next_Formal (First_Formal (E)))));
      --  For formatter methods with profile
      --  (Self, Buffer, Type_Name, Item, Format), return the Item formal.

      --  Append a call to a formatter method with the standard profile
      --  (Self, Buffer, Type_Name, Item, Format):
      --  Lib_Ent (F, S, Type_Name_Lit, Converted_V, Default_Parameters).
      --  Target defaults to Stms; pass a different list to direct the call
      --  elsewhere (e.g., the non-null branch of an access-type if/else).
      --  Item is converted with a real value conversion rather than an
      --  unchecked (bit-level) one, so the call is correct even when
      --  U_Type's representation does not exactly match the target
      --  formal's size (e.g. a signed/modular integer type selected by
      --  its Minimum_Size, which can be narrower than its actual Esize).

      procedure Append_Formatter_Call
        (Lib_Ent : Entity_Id;
         Target  : List_Id := Stms);
      procedure Append_Formatter_Call
        (Lib_Ent : Entity_Id;
         Target  : List_Id := Stms)
      is
      begin
         Append_To (Target,
           Make_Procedure_Call_Statement (Loc,
             Name => New_Occurrence_Of (Lib_Ent, Loc),
             Parameter_Associations => New_List (
               Make_Identifier (Loc, Name_F),
               Make_Identifier (Loc, Name_S),
               Make_String_Literal (Loc, Type_Name),
               Convert_To
                 (Etype (Item_Formal (Lib_Ent)),
                  Make_Identifier (Loc, Name_V)),
               New_Occurrence_Of
                 (RTE (RE_Default_Parameters), Loc))));
      end Append_Formatter_Call;

   --  Start of processing for Build_Elementary_To_String_Procedure

   begin
      Pnam := Make_To_String_Name (Loc, Btyp);

      if Is_Boolean_Type (U_Type) then

         --  Put_Boolean (Self, Buffer, Value : Boolean, Format)
         --  — no Type_Name parameter.

         declare
            Libent       : constant Entity_Id := RTE (RE_Put_Boolean);
            Value_Formal : constant Entity_Id :=
              Next_Formal (Next_Formal (First_Formal (Libent)));
         begin
            Append_To (Stms,
              Make_Procedure_Call_Statement (Loc,
                Name => New_Occurrence_Of (Libent, Loc),
                Parameter_Associations => New_List (
                  Make_Identifier (Loc, Name_F),
                  Make_Identifier (Loc, Name_S),
                  Convert_To
                    (Etype (Value_Formal),
                     Make_Identifier (Loc, Name_V)),
                  New_Occurrence_Of
                    (RTE (RE_Default_Parameters), Loc))));
         end;

      elsif Is_Enumeration_Type (U_Type) then

         --  Call Put_Enumeration with the literal name and the
         --  representation value. T'Image produces the literal name
         --  as a String (= UTF_8_String for ASCII identifiers).
         --  T'Enum_Rep returns the integer representation value.

         declare
            Lib_Ent : constant Entity_Id :=
              RTE (RE_Put_Enumeration);
            Val_Name : constant Node_Id :=
              Make_Attribute_Reference (Loc,
                Prefix         => New_Occurrence_Of (U_Type, Loc),
                Attribute_Name => Name_Image,
                Expressions    => New_List
                  (Make_Identifier (Loc, Name_V)));
            Val_Rep : constant Node_Id :=
              Make_Type_Conversion (Loc,
                Subtype_Mark =>
                  New_Occurrence_Of
                    (Etype (Next_Formal (Item_Formal (Lib_Ent))), Loc),
                Expression =>
                  Make_Attribute_Reference (Loc,
                    Prefix         => New_Occurrence_Of (U_Type, Loc),
                    Attribute_Name => Name_Enum_Rep,
                    Expressions    => New_List
                      (Make_Identifier (Loc, Name_V))));
         begin
            Append_To (Stms,
              Make_Procedure_Call_Statement (Loc,
                Name => New_Occurrence_Of (Lib_Ent, Loc),
                Parameter_Associations => New_List (
                  Make_Identifier (Loc, Name_F),
                  Make_Identifier (Loc, Name_S),
                  Make_String_Literal (Loc, Type_Name),
                  Val_Name,
                  Val_Rep,
                  New_Occurrence_Of
                    (RTE (RE_Default_Parameters), Loc))));
         end;

      elsif Is_Signed_Integer_Type (U_Type) then

         --  Select Put_Integer_N based on U_Type's true minimum size
         --  (Minimum_Size), not its Esize, since an explicit Size clause
         --  can inflate Esize arbitrarily beyond what the declared range
         --  actually needs. Has_To_String_Support already returned False
         --  for types whose Minimum_Size does not fit, so
         --  Integer_Size_Fits is True here when the call is generated
         --  on-demand. The else branch handles the case where the user
         --  explicitly requests To_String for such a type (e.g. via an
         --  attribute reference in a generic), matching the fixed-point
         --  and floating-point handling below.

         --  The bucket thresholds below (8/16/32/64) are the fixed
         --  widths of the Interfaces.Integer_8/16/32/64 formal types
         --  that Put_Integer_8/16/32/64 accept, not the target's own
         --  Standard_Short_Short_Integer_Size/etc., which need not
         --  coincide with them.

         declare
            Val_Size : constant Int := Minimum_Size (U_Type);
         begin
            if Val_Size <= 8 then
               Append_Formatter_Call (RTE (RE_Put_Integer_8));
            elsif Val_Size <= 16 then
               Append_Formatter_Call (RTE (RE_Put_Integer_16));
            elsif Val_Size <= 32 then
               Append_Formatter_Call (RTE (RE_Put_Integer_32));
            elsif Val_Size <= 64 then
               Append_Formatter_Call (RTE (RE_Put_Integer_64));
            elsif Integer_Size_Fits (U_Type) then
               Append_Formatter_Call (RTE (RE_Put_Integer_128));
            else
               Error_Msg_N
                 ("size of integer type too large for To_String; "
                  & "use a 'To_String aspect", Btyp);
               Append_To (Stms,
                 Make_Raise_Program_Error
                   (Loc, Reason => PE_Explicit_Raise));
            end if;
         end;

      elsif Is_Modular_Integer_Type (U_Type) then

         --  See the signed-integer case above for why Minimum_Size,
         --  rather than Esize, drives the bucket selection here, and
         --  why the thresholds are the fixed Interfaces.Unsigned_N
         --  widths rather than the target's Standard integer sizes.

         declare
            Val_Size : constant Int := Minimum_Size (U_Type);
         begin
            if Val_Size <= 8 then
               Append_Formatter_Call (RTE (RE_Put_Unsigned_8));
            elsif Val_Size <= 16 then
               Append_Formatter_Call (RTE (RE_Put_Unsigned_16));
            elsif Val_Size <= 32 then
               Append_Formatter_Call (RTE (RE_Put_Unsigned_32));
            elsif Val_Size <= 64 then
               Append_Formatter_Call (RTE (RE_Put_Unsigned_64));
            elsif Integer_Size_Fits (U_Type) then
               Append_Formatter_Call (RTE (RE_Put_Unsigned_128));
            else
               Error_Msg_N
                 ("size of integer type too large for To_String; "
                  & "use a 'To_String aspect", Btyp);
               Append_To (Stms,
                 Make_Raise_Program_Error
                   (Loc, Reason => PE_Explicit_Raise));
            end if;
         end;

      elsif Is_Floating_Point_Type (U_Type) then

         --  IEEE_Float_32 is 32 bits; IEEE_Float_64 is 64 bits. Sizes
         --  beyond 64 bits (e.g., 80-bit extended) are not yet handled;
         --  Has_To_String_Support already returned False for such types,
         --  so Float_Size_Fits is True here when the call is generated
         --  on-demand. The else branch handles the case where the user
         --  explicitly requests To_String for such a type (e.g. via an
         --  attribute reference in a generic), matching the fixed-point
         --  handling above.

         if P_Size <= 32 then
            Append_Formatter_Call (RTE (RE_Put_Float_32));
         elsif Float_Size_Fits (U_Type) then
            Append_Formatter_Call (RTE (RE_Put_Float_64));
         else
            Error_Msg_N
              ("size of floating-point type too large for To_String; "
               & "use a 'To_String aspect", Btyp);
            Append_To (Stms,
              Make_Raise_Program_Error (Loc, Reason => PE_Explicit_Raise));
         end if;

      elsif Is_Fixed_Point_Type (U_Type) then

         --  Select Put_Fixed_Point_N based on P_Size and pass the Small as
         --  compile-time Scale_Numerator / Scale_Denominator literals.
         --  Has_To_String_Support already returned False for types where the
         --  small components do not fit, so Fixed_Point_Scale_Fits is True
         --  here when the call is generated on-demand. The else branch
         --  handles the case where the user explicitly requests To_String for
         --  such a type (e.g. via an attribute reference in a generic).

         if Fixed_Point_Scale_Fits (U_Type) then
            declare
               RE_Proc  : constant RE_Id :=
                 (if P_Size <= 8   then RE_Put_Fixed_Point_8
                  elsif P_Size <= 16 then RE_Put_Fixed_Point_16
                  elsif P_Size <= 32 then RE_Put_Fixed_Point_32
                  elsif P_Size <= 64 then RE_Put_Fixed_Point_64
                  else                    RE_Put_Fixed_Point_128);
               Lib_Ent    : constant Entity_Id := RTE (RE_Proc);
               Int_Type   : constant Entity_Id :=
                 Etype (Item_Formal (Lib_Ent));
               Scale_Type : constant Entity_Id :=
                 Etype (Next_Formal (Item_Formal (Lib_Ent)));
               Small      : constant Ureal := Small_Value (U_Type);
               Num        : constant Uint  := Norm_Num (Small);
               Den        : constant Uint  := Norm_Den (Small);
            begin
               --  Build the 8-element parameter list in two steps since
               --  New_List supports at most 6 nodes. Scale_Numerator and
               --  Scale_Denominator use Scale_Type rather than Int_Type:
               --  for Put_Fixed_Point_8/16, Scale_Type is Integer_32,
               --  wider than Int_Type (Integer_8/16), since the type's
               --  Small is independent of its representation size and
               --  Fixed_Point_Scale_Fits' bounds for those two are the
               --  same 32-bit bounds used for Put_Fixed_Point_32. Aft is
               --  the type's static 'Aft value (the same one 'Image
               --  uses), computed here rather than at run time so the
               --  number of fractional digits printed always matches
               --  'Image exactly.
               declare
                  Params : constant List_Id := New_List (
                    Make_Identifier (Loc, Name_F),
                    Make_Identifier (Loc, Name_S),
                    Make_String_Literal (Loc, Type_Name),
                    Unchecked_Convert_To
                      (Int_Type, Make_Identifier (Loc, Name_V)),
                    Unchecked_Convert_To
                      (Scale_Type, Make_Integer_Literal (Loc, Num)),
                    Unchecked_Convert_To
                      (Scale_Type, Make_Integer_Literal (Loc, Den)));
               begin
                  Append_To (Params,
                    Make_Integer_Literal (Loc, Aft_Value (U_Type)));
                  Append_To (Params,
                    New_Occurrence_Of (RTE (RE_Default_Parameters), Loc));
                  Append_To (Stms,
                    Make_Procedure_Call_Statement (Loc,
                      Name => New_Occurrence_Of (Lib_Ent, Loc),
                      Parameter_Associations => Params));
               end;
            end;
         else
            Error_Msg_N
              ("small of fixed-point type too large for To_String; "
               & "use a 'To_String aspect", Btyp);
            Append_To (Stms,
              Make_Raise_Program_Error (Loc, Reason => PE_Explicit_Raise));
         end if;

      else
         pragma Assert (Is_Access_Type (U_Type));

         --  Emit "null" for the null value. For non-null:
         --
         --  Access-to-subprogram and access-to-protected-subprogram values
         --  are not access-to-object values, so V.all is not meaningful,
         --  and their representation size is not assumed to be any
         --  particular width (it need not match System.Address, and on
         --  some targets/compilers can depend on further properties, e.g.
         --  accessibility level). The value is unchecked-converted to a
         --  local Storage_Array subtype sized to U_Type's actual
         --  representation and passed to Put_Access.
         --
         --  For a "garden variety" access-to-object type (neither fat
         --  nor extended), V's own representation already *is* a
         --  System.Address, so an unchecked conversion of V gives the
         --  designated object's address, with no need to dereference V.
         --  This matters because V.all'Address would require the
         --  designated type's full view to be visible at whatever point
         --  this on-demand helper gets inserted -- not guaranteed for a
         --  forward-declared, mutually recursive type, where the
         --  insertion point is chosen independently of where the helper
         --  ends up being called from, and a call can precede the
         --  designated type's completion regardless of where the helper
         --  itself is inserted.
         --
         --  Fat and extended access types don't have this single-word
         --  representation, so they still go through V.all'Address.

         declare
            Null_Stms      : constant List_Id := New_List;
            Nonnull_Stms   : constant List_Id := New_List;

            Is_Subp_Access : constant Boolean :=
              Is_Access_Subprogram_Type (Base_Type (U_Type))
                or else
              Is_Access_Protected_Subprogram_Type (Base_Type (U_Type));
         begin
            --  Put_Null_Access (F, S, Type_Name, Default_Parameters)
            --
            --  A dedicated formatter primitive, not Put_UTF_8 with a
            --  literal "null": Put_UTF_8 is also used for unrelated
            --  verbatim text (e.g. a task's identity, below), so it
            --  cannot tell a formatter what is being represented, and
            --  unlike Put_Access/Put_Address below, it carries no
            --  Type_Name either.

            Append_To (Null_Stms,
              Make_Procedure_Call_Statement (Loc,
                Name => New_Occurrence_Of (RTE (RE_Put_Null_Access), Loc),
                Parameter_Associations => New_List (
                  Make_Identifier (Loc, Name_F),
                  Make_Identifier (Loc, Name_S),
                  Make_String_Literal (Loc, Type_Name),
                  New_Occurrence_Of (RTE (RE_Default_Parameters), Loc))));

            if Is_Subp_Access then
               declare
                  Subtype_Ent  : constant Entity_Id :=
                    Make_Temporary (Loc, 'S');
                  Subtype_Decl : constant Node_Id :=
                    Make_Subtype_Declaration (Loc,
                      Defining_Identifier => Subtype_Ent,
                      Subtype_Indication  =>
                        Make_Subtype_Indication (Loc,
                          Subtype_Mark =>
                            New_Occurrence_Of (RTE (RE_Storage_Array), Loc),
                          Constraint   =>
                            Make_Index_Or_Discriminant_Constraint (Loc,
                              Constraints => New_List (
                                Make_Range (Loc,
                                  Low_Bound  =>
                                    Make_Integer_Literal (Loc, 1),
                                  High_Bound =>
                                    Make_Attribute_Reference (Loc,
                                      Prefix         =>
                                        New_Occurrence_Of (U_Type, Loc),
                                      Attribute_Name =>
                                     Name_Max_Size_In_Storage_Elements))))));
               begin
                  Append_To (Nonnull_Stms,
                    Make_Block_Statement (Loc,
                      Declarations               =>
                        New_List (Subtype_Decl),
                      Handled_Statement_Sequence =>
                        Make_Handled_Sequence_Of_Statements (Loc,
                          Statements => New_List (
                            Make_Procedure_Call_Statement (Loc,
                              Name                   =>
                                New_Occurrence_Of (RTE (RE_Put_Access), Loc),
                              Parameter_Associations => New_List (
                                Make_Identifier (Loc, Name_F),
                                Make_Identifier (Loc, Name_S),
                                Make_String_Literal (Loc, Type_Name),
                                Unchecked_Convert_To
                                  (Subtype_Ent,
                                   Make_Identifier (Loc, Name_V)),
                                New_Occurrence_Of
                                  (RTE (RE_Default_Parameters), Loc)))))));
               end;
            elsif not Is_Extended_Access_Type (Base_Type (U_Type))
              and then P_Size = System_Address_Size
            then
               Append_To (Nonnull_Stms,
                 Make_Procedure_Call_Statement (Loc,
                   Name                   =>
                     New_Occurrence_Of (RTE (RE_Put_Address), Loc),
                   Parameter_Associations => New_List (
                     Make_Identifier (Loc, Name_F),
                     Make_Identifier (Loc, Name_S),
                     Make_String_Literal (Loc, Type_Name),
                     Unchecked_Convert_To
                       (RTE (RE_Address), Make_Identifier (Loc, Name_V)),
                     New_Occurrence_Of (RTE (RE_Default_Parameters), Loc))));

            else
               Append_To (Nonnull_Stms,
                 Make_Procedure_Call_Statement (Loc,
                   Name                   =>
                     New_Occurrence_Of (RTE (RE_Put_Address), Loc),
                   Parameter_Associations => New_List (
                     Make_Identifier (Loc, Name_F),
                     Make_Identifier (Loc, Name_S),
                     Make_String_Literal (Loc, Type_Name),
                     Make_Attribute_Reference (Loc,
                       Prefix         =>
                         Make_Explicit_Dereference (Loc,
                           Make_Identifier (Loc, Name_V)),
                       Attribute_Name => Name_Address),
                     New_Occurrence_Of (RTE (RE_Default_Parameters), Loc))));
            end if;

            Append_To (Stms,
              Make_If_Statement (Loc,
                Condition =>
                  Make_Op_Eq (Loc,
                    Left_Opnd  => Make_Identifier (Loc, Name_V),
                    Right_Opnd => Make_Null (Loc)),
                Then_Statements => Null_Stms,
                Else_Statements => Nonnull_Stms));
         end;
      end if;

      Build_Imaginal_Proc
        (Attribute_To_String, Loc, Btyp, Decl, Pnam, Stms, Use_Formatter);
   end Build_Elementary_To_String_Procedure;

   ---------------------------------
   -- Build_String_Put_Image_Call --
   ---------------------------------

   function Build_String_Put_Image_Call (N : Node_Id) return Node_Id is
      Loc     : constant Source_Ptr := Sloc (N);
      P_Type  : constant Entity_Id  := Entity (Prefix (N));
      U_Type  : constant Entity_Id  := Underlying_Type (P_Type);
      R       : constant Entity_Id  := Root_Type (U_Type);
      Sink    : constant Node_Id    := First (Expressions (N));
      Item    : constant Node_Id    := Next (Sink);
      Lib_RE  : RE_Id;
      use Stand;
   begin
      pragma Assert (Is_String_Type (U_Type));
      pragma Assert (not RTU_Loaded (Interfaces_C)
        or else Enclosing_Lib_Unit_Entity (U_Type)
                  /= RTU_Entity (Interfaces_C));

      if R = Standard_String then
         Lib_RE := RE_Put_Image_String;
      elsif R = Standard_Wide_String then
         Lib_RE := RE_Put_Image_Wide_String;
      elsif R = Standard_Wide_Wide_String then
         Lib_RE := RE_Put_Image_Wide_Wide_String;

      else
         --  Handle custom string types. For example:

         --     type T is array (1 .. 10) of Character;
         --     Obj : T := (others => 'A');
         --     ...
         --     Put (Obj'Image);

         declare
            C_Type : Entity_Id;

         begin
            if Is_Private_Type (R) then
               C_Type := Component_Type (Full_View (R));
            else
               C_Type := Component_Type (R);
            end if;

            C_Type := Root_Type (Underlying_Type (C_Type));

            if C_Type = Standard_Character then
               Lib_RE := RE_Put_Image_String;
            elsif C_Type = Standard_Wide_Character then
               Lib_RE := RE_Put_Image_Wide_String;
            elsif C_Type = Standard_Wide_Wide_Character then
               Lib_RE := RE_Put_Image_Wide_Wide_String;
            else
               raise Program_Error;
            end if;
         end;
      end if;

      --  Convert parameter to the required type (i.e. the type of the
      --  corresponding parameter), and call the appropriate routine.
      --  We set the Conversion_OK flag in case the type is private.

      declare
         Libent : constant Entity_Id := RTE (Lib_RE);
         Conv   : constant Node_Id :=
           OK_Convert_To
            (Etype (Next_Formal (First_Formal (Libent))),
             Relocate_Node (Item));
      begin
         --  Do not output string delimiters if this is part of an
         --  interpolated string literal.

         if Nkind (Parent (N)) = N_Expression_With_Actions
           and then Nkind (Original_Node (Parent (N)))
                      = N_Interpolated_String_Literal
         then
            return
              Make_Procedure_Call_Statement (Loc,
                Name => New_Occurrence_Of (Libent, Loc),
                Parameter_Associations => New_List (
                  Relocate_Node (Sink),
                  Conv,
                  New_Occurrence_Of (Stand.Standard_False, Loc)));
         else
            return
              Make_Procedure_Call_Statement (Loc,
                Name => New_Occurrence_Of (Libent, Loc),
                Parameter_Associations => New_List (
                  Relocate_Node (Sink),
                  Conv));
         end if;
      end;
   end Build_String_Put_Image_Call;

   ----------------------------------
   -- Build_String_To_String_Call --
   ----------------------------------

   function Build_String_To_String_Call (N : Node_Id) return Node_Id is
      Loc    : constant Source_Ptr := Sloc (N);
      P_Type : constant Entity_Id  := Entity (Prefix (N));
      U_Type : constant Entity_Id  := Underlying_Type (P_Type);
      R      : constant Entity_Id  := Root_Type (U_Type);
      F_Arg  : constant Node_Id    := First (Expressions (N));
      S_Arg  : constant Node_Id    := Next (F_Arg);
      Item   : constant Node_Id    := Next (S_Arg);
      Lib_RE : RE_Id;
      use Stand;

   begin
      pragma Assert (Is_String_Type (U_Type));

      if R = Standard_String then
         Lib_RE := RE_Put;
      elsif R = Standard_Wide_String then
         Lib_RE := RE_Wide_Put;
      elsif R = Standard_Wide_Wide_String then
         Lib_RE := RO_TF_Wide_Wide_Put;

      else
         --  Handle custom string types, analogous to
         --  Build_String_Put_Image_Call.

         declare
            C_Type : Entity_Id;

         begin
            if Is_Private_Type (R) then
               C_Type := Component_Type (Full_View (R));
            else
               C_Type := Component_Type (R);
            end if;

            C_Type := Root_Type (Underlying_Type (C_Type));

            if C_Type = Standard_Character then
               Lib_RE := RE_Put;
            elsif C_Type = Standard_Wide_Character then
               Lib_RE := RE_Wide_Put;
            elsif C_Type = Standard_Wide_Wide_Character then
               Lib_RE := RO_TF_Wide_Wide_Put;
            else
               raise Program_Error;
            end if;
         end;
      end if;

      --  Convert parameter to the required type (i.e. the type of the
      --  Item formal), and call the appropriate formatter method. We set
      --  the Conversion_OK flag in case the type is private.

      declare
         Libent : constant Entity_Id := RTE (Lib_RE);
         Conv   : constant Node_Id :=
           OK_Convert_To
            (Etype (Next_Formal (Next_Formal (First_Formal (Libent)))),
             Relocate_Node (Item));
      begin
         return
           Make_Procedure_Call_Statement (Loc,
             Name => New_Occurrence_Of (Libent, Loc),
             Parameter_Associations => New_List (
               Convert_To
                 (Class_Wide_Type (RTE (RE_Root_Formatter_Type)), F_Arg),
               Relocate_Node (S_Arg),
               Conv,
               New_Occurrence_Of (RTE (RE_Default_Parameters), Loc)));
      end;
   end Build_String_To_String_Call;

   ------------------------------------
   -- Build_Protected_Put_Image_Call --
   ------------------------------------

   --  For "Protected_Type'Put_Image (S, Protected_Object)", build:
   --
   --    Put_Image_Protected (S);
   --
   --  The protected object is not passed.

   function Build_Protected_Put_Image_Call (N : Node_Id) return Node_Id is
      Loc    : constant Source_Ptr := Sloc (N);
      Sink   : constant Node_Id    := First (Expressions (N));
      Lib_RE : constant RE_Id      := RE_Put_Image_Protected;
      Libent : constant Entity_Id  := RTE (Lib_RE);
   begin
      return
        Make_Procedure_Call_Statement (Loc,
          Name => New_Occurrence_Of (Libent, Loc),
          Parameter_Associations => New_List (
            Relocate_Node (Sink)));
   end Build_Protected_Put_Image_Call;

   -------------------------------
   -- Build_Task_Put_Image_Call --
   -------------------------------

   --  For "Task_Type'Put_Image (S, Task_Object)", build:
   --
   --    Put_Image_Task (S, Task_Object'Identity);
   --
   --  The task object is not passed; its Task_Id is.

   function Build_Task_Put_Image_Call (N : Node_Id) return Node_Id is
      Loc    : constant Source_Ptr := Sloc (N);
      Sink   : constant Node_Id    := First (Expressions (N));
      Item   : constant Node_Id    := Next (Sink);
      Lib_RE : constant RE_Id      := RE_Put_Image_Task;
      Libent : constant Entity_Id  := RTE (Lib_RE);

      Task_Id : constant Node_Id :=
        Make_Attribute_Reference (Loc,
          Prefix => Relocate_Node (Item),
          Attribute_Name => Name_Identity,
          Expressions => No_List);

   begin
      return
        Make_Procedure_Call_Statement (Loc,
          Name => New_Occurrence_Of (Libent, Loc),
          Parameter_Associations => New_List (
            Relocate_Node (Sink),
            Task_Id));
   end Build_Task_Put_Image_Call;

   ------------------------------------
   -- Build_Task_To_String_Procedure --
   ------------------------------------

   --  For "Task_Type'To_String (F, S, V)", builds the default TSS body:
   --
   --    procedure T_TS
   --      (F : in out Root_Formatter_Type'Class;
   --       S : in out Root_Buffer_Type'Class;
   --       V : Task_Type)
   --    is
   --    begin
   --       Open_Task (F, S, "Pkg.Task_Type", Default_Parameters);
   --       Put (F, S, Ada.Task_Identification.Image (V'Identity),
   --            Default_Parameters);
   --       List_Discriminant (F, S, "DISC", Default_Parameters); -- per disc
   --       Disc_Type'To_String (F, S, V.Disc);                   -- per disc
   --       Close (F, S);
   --    end T_TS;

   procedure Build_Task_To_String_Procedure
     (Typ           : Entity_Id;
      Decl          : out Node_Id;
      Pnam          : out Entity_Id;
      Use_Formatter : Boolean)
   is
      Loc   : constant Source_Ptr := Sloc (Typ);
      Btyp  : constant Entity_Id  := Base_Type (Typ);
      Stms  : constant List_Id    := New_List;

      Type_Name : constant String_Id := Formatter_Type_Name (Btyp);

   begin
      --  Unlike a tagged type's predefined primitive, this helper is
      --  only ever built on demand, after the caller's own F actual
      --  has already been legality-checked as Root_Formatter_Type'
      --  Class (see Check_To_String_Attribute), so Use_Formatter is
      --  always True here.

      pragma Assert (Use_Formatter);

      --  Open_Task (F, S, "Pkg.Task_Type", Default_Parameters)

      Append_To (Stms,
        Make_Procedure_Call_Statement (Loc,
          Name => New_Occurrence_Of (RTE (RE_Open_Task), Loc),
          Parameter_Associations => New_List (
            Make_Identifier (Loc, Name_F),
            Make_Identifier (Loc, Name_S),
            Make_String_Literal (Loc, Type_Name),
            New_Occurrence_Of (RTE (RE_Default_Parameters), Loc))));

      --  Put_UTF_8 (F, S, Ada.Task_Identification.Image (V'Identity),
      --             Default_Parameters)
      --
      --  Put_UTF_8, not Put: the task identity is written verbatim, not
      --  as a quoted string value (matching Put_Image_Task's convention
      --  of writing the identity directly inside "(task ...)" with no
      --  quotes around it).

      Append_To (Stms,
        Make_Procedure_Call_Statement (Loc,
          Name => New_Occurrence_Of (RTE (RO_TF_Put_UTF_8), Loc),
          Parameter_Associations => New_List (
            Make_Identifier (Loc, Name_F),
            Make_Identifier (Loc, Name_S),
            Make_Function_Call (Loc,
              Name => New_Occurrence_Of (RTE (RO_AT_Image), Loc),
              Parameter_Associations => New_List (
                Make_Attribute_Reference (Loc,
                  Prefix         => Make_Identifier (Loc, Name_V),
                  Attribute_Name => Name_Identity,
                  Expressions    => No_List))),
            New_Occurrence_Of (RTE (RE_Default_Parameters), Loc))));

      --  For each discriminant: List_Discriminant + discriminant To_String

      if Has_Discriminants (Btyp) then
         declare
            Disc : Entity_Id := First_Discriminant (Btyp);
         begin
            while Present (Disc) loop
               declare
                  Disc_Typ : constant Entity_Id :=
                    Put_Image_Base_Type (Etype (Disc));
                  Disc_Val : constant Node_Id :=
                    Make_Selected_Component (Loc,
                      Prefix        => Make_Identifier (Loc, Name_V),
                      Selector_Name => New_Occurrence_Of (Disc, Loc));
               begin
                  Append_To (Stms,
                    Make_Procedure_Call_Statement (Loc,
                      Name => New_Occurrence_Of
                                (RTE (RE_List_Discriminant), Loc),
                      Parameter_Associations => New_List (
                        Make_Identifier (Loc, Name_F),
                        Make_Identifier (Loc, Name_S),
                        Make_String_Literal
                          (Loc, To_Upper (Get_Name_String (Chars (Disc)))),
                        New_Occurrence_Of
                          (RTE (RE_Default_Parameters), Loc))));

                  if Has_To_String_Support (Disc_Typ) then
                     Append_To (Stms,
                       Make_Attribute_Reference (Loc,
                         Prefix         =>
                           New_Occurrence_Of (Disc_Typ, Loc),
                         Attribute_Name => Name_To_String,
                         Expressions    => New_List (
                           Make_Identifier (Loc, Name_F),
                           Make_Identifier (Loc, Name_S),
                           Disc_Val)));
                  else
                     Append_To (Stms,
                       Make_Attribute_Reference (Loc,
                         Prefix         =>
                           New_Occurrence_Of (Disc_Typ, Loc),
                         Attribute_Name => Name_Put_Image,
                         Expressions    => New_List (
                           Make_Identifier (Loc, Name_S),
                           Disc_Val)));
                  end if;
               end;

               Disc := Next_Discriminant (Disc);
            end loop;
         end;
      end if;

      --  Close (F, S)

      Append_To (Stms,
        Make_Procedure_Call_Statement (Loc,
          Name => New_Occurrence_Of (RTE (RE_Close), Loc),
          Parameter_Associations => New_List (
            Make_Identifier (Loc, Name_F),
            Make_Identifier (Loc, Name_S))));

      Pnam := Make_To_String_Name (Loc, Btyp);
      Build_Imaginal_Proc
        (Attribute_To_String, Loc, Btyp, Decl, Pnam, Stms, Use_Formatter);
   end Build_Task_To_String_Procedure;

   -------------------------------------
   -- Build_Record_Imaginal_Procedure --
   -------------------------------------

   --  Builds either a Put_Image or To_String procedure body for a record
   --  type, depending on Attr. Both forms share the same recursive
   --  component-list traversal; only the calls emitted at each step differ.
   --
   --  Put_Image form (Attr = Attribute_Put_Image):
   --    procedure Put_Image (S : in out Sink'Class; V : Typ) is
   --    begin
   --       Record_Before (S);
   --       Component_Type'Put_Image (S, V.component);  -- per component
   --       ...
   --       Record_After (S);
   --    end Put_Image;
   --
   --  To_String form (Attr = Attribute_To_String):
   --    procedure Typ_TS
   --      (F : in out Root_Formatter_Type'Class;
   --       S : in out Root_Buffer_Type'Class;
   --       V : Typ)
   --    is
   --    begin
   --       Open_Record (F, S, "PKG.TYP", Default_Parameters);
   --       List_Component (F, S, "comp", Default_Parameters);
   --       Component_Type'To_String (F, S, V.comp);    -- per component
   --       ...
   --       Close (F, S);
   --    end Typ_TS;

   procedure Build_Record_Imaginal_Procedure
     (Attr          : Image_Attribute_Id;
      Typ           : Entity_Id;
      Decl          : out Node_Id;
      Pnam          : out Entity_Id;
      Use_Formatter : Boolean)
   is
      Loc  : constant Source_Ptr := Sloc (Typ);
      Btyp : constant Entity_Id := Base_Type (Typ);
      pragma Assert (not Is_Class_Wide_Type (Btyp));
      pragma Assert (not Is_Unchecked_Union (Btyp));

      First_Time : Boolean := True;
      --  Used only in the Put_Image traversal for Record_Between placement

      function Make_Component_List_Attributes (CL : Node_Id) return List_Id;
      --  Returns a list of statements to process the components referenced
      --  in the given component list. Called for the main component list
      --  and then recursively for variants.

      function Make_Component_Attributes (Clist : List_Id) return List_Id;
      --  Given Clist, a component items list, construct a series of
      --  statements for componentwise processing. Called for the
      --  discriminants, and then from Make_Component_List_Attributes for
      --  each list (including in variants).

      procedure Append_Component_Attr (Clist : List_Id; C : Entity_Id);
      --  Given C, the entity for a discriminant or component, build a call
      --  to Component_Type'Put_Image or Component_Type'To_String for the
      --  corresponding component value, and append it onto Clist.

      function Make_Component_Header (C : Entity_Id) return Node_Id;
      --  Returns the call that announces a component to the output:
      --    Put_Image: Put_UTF_8 (S, "NAME => ")
      --    To_String: List_Component (F, S, "name", Default_Parameters)
      --               or List_Discriminant (F, S, "name", Default_Parameters)

      function Null_Record_Default_Implementation_OK
        (Null_Record_Type : Entity_Id) return Boolean
      is
        (if Has_Aspect (Null_Record_Type, Aspect_Put_Image)
           then False
         elsif not Is_Derived_Type
                     (Implementation_Base_Type (Null_Record_Type))
           then True
         else Null_Record_Default_Implementation_OK
                (Implementation_Base_Type (Etype (Null_Record_Type))));
      --  Returns True iff ok to emit "(NULL RECORD)" for the given null
      --  record type. Only meaningful when Attr = Attribute_Put_Image.

      function Make_Nondispatching_Ancestor_Value
        (Anc_Typ : Entity_Id) return Node_Id;
      --  Returns a nondispatching view conversion of V (the local
      --  identifier holding the current value) to Anc_Typ, for use as
      --  the value argument when delegating To_String to Anc_Typ's own
      --  primitive. Built directly as a type conversion marked
      --  Is_Expanded_Super, rather than via the V'Super attribute
      --  reference: analyzing an explicit 'Super reference resolves its
      --  target type through Visible_Ancestors, which substitutes an
      --  ancestor's full view whenever one is available in the symbol
      --  table, regardless of whether that full view is actually
      --  visible from the point being analyzed. For an ancestor whose
      --  full view belongs to a foreign private type (e.g. a library
      --  container type) not visible from Typ's own unit, that
      --  substitution gives the value argument a type that doesn't
      --  match the ancestor's own To_String formal, even though
      --  Anc_Typ itself -- already used for the delegated call's own
      --  prefix -- is exactly right.

      ------------------------------------
      -- Make_Component_List_Attributes --
      ------------------------------------

      function Make_Component_List_Attributes (CL : Node_Id) return List_Id is
         CI : constant List_Id := Component_Items (CL);
         VP : constant Node_Id := Variant_Part (CL);

         Result : List_Id;
         Alts   : List_Id;
         V      : Node_Id;
         DC     : Node_Id;
         DCH    : List_Id;
         D_Ref  : Node_Id;

      begin
         Result := Make_Component_Attributes (CI);

         if Present (VP) then
            Alts := New_List;

            V := First_Non_Pragma (Variants (VP));
            while Present (V) loop
               DCH := New_List;

               DC := First (Discrete_Choices (V));
               while Present (DC) loop
                  Append_To (DCH, New_Copy_Tree (DC));
                  Next (DC);
               end loop;

               Append_To (Alts,
                 Make_Case_Statement_Alternative (Loc,
                   Discrete_Choices => DCH,
                   Statements =>
                     Make_Component_List_Attributes (Component_List (V))));
               Next_Non_Pragma (V);
            end loop;

            --  Note: in the following, we use New_Occurrence_Of for the
            --  selector, since there are cases in which we make a reference
            --  to a hidden discriminant that is not visible.

            D_Ref :=
              Make_Selected_Component (Loc,
                 Prefix        => Make_Identifier (Loc, Name_V),
                 Selector_Name =>
                   New_Occurrence_Of (Entity (Name (VP)), Loc));

            Append_To (Result,
              Make_Case_Statement (Loc,
                Expression   => D_Ref,
                Alternatives => Alts));
         end if;

         return Result;
      end Make_Component_List_Attributes;

      ----------------------------------------
      -- Make_Nondispatching_Ancestor_Value --
      ----------------------------------------

      function Make_Nondispatching_Ancestor_Value
        (Anc_Typ : Entity_Id) return Node_Id
      is
         Conv : constant Node_Id :=
           Make_Type_Conversion (Loc,
             Subtype_Mark => New_Occurrence_Of (Anc_Typ, Loc),
             Expression   => Make_Identifier (Loc, Name_V));
      begin
         Set_Is_Expanded_Super (Conv);
         return Conv;
      end Make_Nondispatching_Ancestor_Value;

      ---------------------------
      -- Append_Component_Attr --
      ---------------------------

      procedure Append_Component_Attr (Clist : List_Id; C : Entity_Id) is
         Component_Typ : constant Entity_Id := Put_Image_Base_Type (Etype (C));
         Selected_Comp : constant Node_Id :=
           Make_Selected_Component (Loc,
             Prefix        => Make_Identifier (Loc, Name_V),
             Selector_Name => New_Occurrence_Of (C, Loc));
      begin
         if Attr = Attribute_Put_Image then
            if Is_Mutably_Tagged_Type (Component_Typ) then
               pragma Assert (not Is_Mutably_Tagged_Type (Etype (C)));

               Make_Mutably_Tagged_Conversion (Selected_Comp,
                                               Typ => Component_Typ);

               pragma Assert (Is_Mutably_Tagged_Type (Etype (Selected_Comp)));

               Put_Specific_Type_Name_Qualifier (Loc,
                  Stms              => Clist,
                  Tagged_Obj        => Selected_Comp,
                  Buffer_Name       => Make_Identifier (Loc, Name_S),
                  Is_Interface_Type => False);
            end if;

            Append_To (Clist,
              Make_Attribute_Reference (Loc,
                Prefix         => New_Occurrence_Of (Component_Typ, Loc),
                Attribute_Name => Name_Put_Image,
                Expressions    => New_List (Make_Identifier (Loc, Name_S),
                                            Selected_Comp)));
         else
            --  To_String path. Unlike the Put_Image branch above, a
            --  mutably tagged Component_Typ needs no special case: the
            --  call generated below already dispatches on the
            --  component's actual tag.

            if Has_To_String_Support (Component_Typ) then
               declare
                  --  For the _parent component of a tagged extension
                  --  type, use a nondispatching conversion of V to
                  --  Component_Typ as the value argument, rather than
                  --  the selected component v._parent, to get a
                  --  nondispatching call. This avoids the infinite
                  --  recursion that would result from dispatching back
                  --  to the child's own TSS.

                  V_Arg : constant Node_Id :=
                    (if Chars (C) = Name_uParent
                       and then Is_Tagged_Type (Component_Typ)
                     then
                       Make_Nondispatching_Ancestor_Value (Component_Typ)
                     else Selected_Comp);
               begin
                  Append_To (Clist,
                    Make_Attribute_Reference (Loc,
                      Prefix         =>
                        New_Occurrence_Of (Component_Typ, Loc),
                      Attribute_Name => Name_To_String,
                      Expressions    => New_List (
                        Make_Identifier (Loc, Name_F),
                        Make_Identifier (Loc, Name_S),
                        V_Arg)));
               end;

            else
               --  Component type does not support To_String (e.g., declared
               --  in a predefined unit without extensions enabled). Fall back
               --  to Put_Image for the component value; the formatter still
               --  handles the surrounding structure.

               Append_To (Clist,
                 Make_Attribute_Reference (Loc,
                   Prefix         =>
                     New_Occurrence_Of (Component_Typ, Loc),
                   Attribute_Name => Name_Put_Image,
                   Expressions    => New_List (
                     Make_Identifier (Loc, Name_S),
                     Selected_Comp)));
            end if;
         end if;
      end Append_Component_Attr;

      ---------------------------
      -- Make_Component_Header --
      ---------------------------

      function Make_Component_Header (C : Entity_Id) return Node_Id is
         Name : constant Name_Id := Chars (Defining_Identifier (C));
         pragma Assert (Name /= Name_uParent);

      --  Start of processing for Make_Component_Header

      begin
         if Attr = Attribute_Put_Image then
            return
              Make_Procedure_Call_Statement (Loc,
                Name => New_Occurrence_Of (RTE (RE_Put_UTF_8), Loc),
                Parameter_Associations => New_List
                  (Make_Identifier (Loc, Name_S),
                   Make_String_Literal (Loc,
                     To_Upper (Get_Name_String (Name)) & " => ")));
         else
            --  To_String path

            declare
               Is_Disc : constant Boolean :=
                 Nkind (C) = N_Discriminant_Specification;
               RE : constant RE_Id :=
                 (if Is_Disc
                  then RE_List_Discriminant
                  else RE_List_Component);
            begin
               return
                 Make_Procedure_Call_Statement (Loc,
                   Name => New_Occurrence_Of (RTE (RE), Loc),
                   Parameter_Associations => New_List (
                     Make_Identifier (Loc, Name_F),
                     Make_Identifier (Loc, Name_S),
                     Make_String_Literal
                       (Loc, To_Upper (Get_Name_String (Name))),
                     New_Occurrence_Of
                       (RTE (RE_Default_Parameters), Loc)));
            end;
         end if;
      end Make_Component_Header;

      -------------------------------
      -- Make_Component_Attributes --
      -------------------------------

      function Make_Component_Attributes (Clist : List_Id) return List_Id is
         Item   : Node_Id;
         Result : List_Id;

      begin
         Result := New_List;

         if Present (Clist) then
            Item := First (Clist);

            --  Loop through components, skipping all internal components,
            --  which are not part of the value (e.g. _Tag), except that we
            --  don't skip the _Parent, since we do want to process that
            --  recursively.

            while Present (Item) loop
               if Nkind (Item) in
                    N_Component_Declaration | N_Discriminant_Specification
               then
                  if Chars (Defining_Identifier (Item)) = Name_uParent then
                     if Attr = Attribute_Put_Image then
                        declare
                           Parent_Type : constant Entity_Id :=
                             Implementation_Base_Type
                               (Etype (Defining_Identifier (Item)));

                           Parent_Aspect_Spec : constant Node_Id :=
                             Find_Aspect (Parent_Type, Aspect_Put_Image);

                           Parent_Type_Decl : constant Node_Id :=
                             Declaration_Node (Parent_Type);

                           Parent_Rdef : Node_Id :=
                             Type_Definition (Parent_Type_Decl);
                        begin
                           --  If parent type has a noninherited
                           --  explicitly-specified Put_Image aspect spec,
                           --  display parent part by calling specified
                           --  procedure, and then use extension-aggregate
                           --  syntax for the remaining components as per
                           --  RM 4.10(15/5); otherwise, "look through" the
                           --  parent component to its components — we don't
                           --  want the image text to include mention of a
                           --  "_parent" component.

                           if Present (Parent_Aspect_Spec) and then
                             Entity (Parent_Aspect_Spec) = Parent_Type
                           then
                              Append_Component_Attr
                                (Result, Defining_Identifier (Item));

                              --  Omit " with " if no subsequent components

                              if not Is_Null_Extension_Of
                                       (Descendant => Typ,
                                        Ancestor => Parent_Type)
                              then
                                 Append_To (Result,
                                   Make_Procedure_Call_Statement (Loc,
                                      Name =>
                                        New_Occurrence_Of
                                          (RTE (RE_Put_UTF_8), Loc),
                                      Parameter_Associations => New_List
                                        (Make_Identifier (Loc, Name_S),
                                         Make_String_Literal
                                           (Loc, " with "))));
                              end if;
                           else
                              if Nkind (Parent_Rdef) =
                                   N_Derived_Type_Definition
                              then
                                 Parent_Rdef :=
                                   Record_Extension_Part (Parent_Rdef);
                              end if;

                              if Present (Component_List (Parent_Rdef)) then
                                 Append_List_To (Result,
                                   Make_Component_List_Attributes
                                      (Component_List (Parent_Rdef)));
                              end if;
                           end if;
                        end;

                     else
                        --  To_String: if the parent type has To_String
                        --  support, call the parent type's To_String, which
                        --  includes its own Open_Record/Close; formatters
                        --  that care about type-level nesting can track the
                        --  Open/Close stack. Otherwise (parent compiled
                        --  without -gnatX0), the parent's To_String is
                        --  itself a fallback that delegates to Put_Image
                        --  and so never calls back into the formatter;
                        --  calling it here would leave the formatter's
                        --  field-separator bookkeeping in whatever state it
                        --  was in before this component, causing a missing
                        --  separator before the next field. Instead, look
                        --  through to the parent's own components and
                        --  process them as if they were this type's own,
                        --  mirroring the Put_Image case above.

                        declare
                           Parent_Type : constant Entity_Id :=
                             Implementation_Base_Type
                               (Etype (Defining_Identifier (Item)));
                        begin
                           if Is_Null_Record_Type
                                (Parent_Type, Ignore_Privacy => True)
                             and then No
                               (Find_Aspect (Parent_Type, Aspect_To_String,
                                             Or_Rep_Item => True))
                           then
                              --  An empty default parent contributes no text

                              null;

                           elsif Has_To_String_Support (Parent_Type) then
                              Append_Component_Attr
                                (Result, Defining_Identifier (Item));

                           else
                              declare
                                 Parent_Type_Decl : constant Node_Id :=
                                   Declaration_Node (Parent_Type);

                                 Parent_Rdef : Node_Id :=
                                   Type_Definition (Parent_Type_Decl);
                              begin
                                 if Nkind (Parent_Rdef) =
                                      N_Derived_Type_Definition
                                 then
                                    Parent_Rdef :=
                                      Record_Extension_Part (Parent_Rdef);
                                 end if;

                                 if Present (Component_List (Parent_Rdef))
                                 then
                                    Append_List_To (Result,
                                      Make_Component_List_Attributes
                                        (Component_List (Parent_Rdef)));
                                 end if;
                              end;
                           end if;
                        end;
                     end if;

                  elsif not Is_Internal_Name
                              (Chars (Defining_Identifier (Item)))
                  then
                     if Attr = Attribute_Put_Image then
                        if First_Time then
                           First_Time := False;
                        else
                           Append_To (Result,
                             Make_Procedure_Call_Statement (Loc,
                               Name =>
                                 New_Occurrence_Of
                                   (RTE (RE_Record_Between), Loc),
                               Parameter_Associations => New_List
                                 (Make_Identifier (Loc, Name_S))));
                        end if;
                     end if;

                     --  For To_String: no between-field separator in
                     --  generated code; the formatter handles it.

                     Append_To (Result, Make_Component_Header (Item));
                     Append_Component_Attr
                       (Result, Defining_Identifier (Item));
                  end if;
               end if;

               Next (Item);
            end loop;
         end if;

         return Result;
      end Make_Component_Attributes;

      Stms : constant List_Id := New_List;
      Rdef : Node_Id;
      Type_Decl : constant Node_Id :=
        Declaration_Node (Base_Type (Underlying_Type (Btyp)));

      procedure Build_Fallback_Body;
      --  Generate a fallback body for the case where Put_Image or To_String
      --  is not fully enabled for Btyp. The To_String case raises
      --  Program_Error for Root_Buffer_Type or any predefined unit (to
      --  avoid cyclic dependencies), otherwise delegates to Btyp'Put_Image,
      --  dropping the unused formatter argument. The Put_Image case only
      --  needs the narrower Root_Buffer_Type check (predefined tagged
      --  types are already excluded earlier, by Put_Image_Enabled; other
      --  predefined units have no such cyclic-dependency concern), so it
      --  calls Put_Image_Unknown in every other case.

      procedure Build_Fallback_Body is
      begin
         if Attr = Attribute_To_String then
            if Is_RTE (Btyp, RE_Root_Buffer_Type)
              or else Is_Predefined_Unit (Get_Code_Unit (Btyp))
            then
               --  Avoid introducing cyclic dependencies between predefined
               --  units: predefined units that are (directly or
               --  transitively) withed by Ada.Strings.Text_Formatters
               --  cannot call Put_Image_Unknown (or Btyp'Put_Image,
               --  transitively) without creating a circularity. Generating
               --  a Program_Error body is safe: for abstract types the
               --  slot is unreachable, and predefined concrete tagged
               --  types should not rely on the generic Unknown fallback.

               Append_To (Stms,
                 Make_Raise_Program_Error
                   (Loc, Reason => PE_Explicit_Raise));

            else
               --  Non-extension units: delegate to Put_Image, dropping the
               --  formatter argument on the floor.

               Append_To (Stms,
                 Make_Attribute_Reference (Loc,
                   Prefix         => New_Occurrence_Of (Btyp, Loc),
                   Attribute_Name => Name_Put_Image,
                   Expressions    => New_List (
                     Make_Identifier (Loc, Name_S),
                     Make_Identifier (Loc, Name_V))));
            end if;

         elsif Is_RTE (Btyp, RE_Root_Buffer_Type) then

            --  Avoid introducing a cyclic dependency between
            --  Ada.Strings.Text_Buffers and System.Put_Images.

            Append_To (Stms,
              Make_Raise_Program_Error (Loc, Reason => PE_Explicit_Raise));

         else
            declare
               Type_Name : String_Id;
               Args      : constant List_Id := New_List;
            begin
               --  Deliberately not Formatter_Type_Name: its empty-string
               --  convention was chosen fresh for To_String's own
               --  formatter-protocol Type_Name arguments, matching
               --  Ada.Exceptions.Exception_Name and Ada.Tags.
               --  Expanded_Name. This call instead preserves Put_Image's
               --  own established (pre-To_String) behavior: when
               --  Discard_Names applies, the literal string below is
               --  used, distinct from what any real type name or the
               --  empty-string convention could produce.

               if Global_Discard_Names or else Discard_Names (Typ) then
                  Start_String;
                  Store_String_Chars ("(DISCARDED TYPE NAME)");
                  Type_Name := End_String;
               else
                  Type_Name :=
                    Fully_Qualified_Name_String (Btyp, Append_NUL => False);
               end if;

               Append_To (Args, Make_Identifier (Loc, Name_S));
               Append_To (Args, Make_String_Literal (Loc, Type_Name));

               Append_To (Stms,
                 Make_Procedure_Call_Statement (Loc,
                   Name                   =>
                     New_Occurrence_Of (RTE (RE_Put_Image_Unknown), Loc),
                   Parameter_Associations => Args));
            end;
         end if;
      end Build_Fallback_Body;

   --  Start of processing for Build_Record_Imaginal_Procedure

   begin
      if Attr = Attribute_Put_Image then
         if Ada_Version < Ada_2022
           or else not Put_Image_Enabled (Btyp)
         then
            Build_Fallback_Body;

         elsif Is_Null_Record_Type (Btyp, Ignore_Privacy => True)
           and then Null_Record_Default_Implementation_OK (Btyp)
         then
            --  Interface types take this path

            Append_To (Stms,
              Make_Procedure_Call_Statement (Loc,
                Name => New_Occurrence_Of (RTE (RE_Put_UTF_8), Loc),
                Parameter_Associations => New_List
                  (Make_Identifier (Loc, Name_S),
                   Make_String_Literal (Loc, "(NULL RECORD)"))));

         elsif Is_Derived_Type (Btyp)
             and then
               (not Is_Tagged_Type (Btyp) or else Is_Null_Extension (Btyp))
         then
            --  Known limitation: an untagged derived type whose discriminants
            --  constrain those of the parent (possibly with fewer
            --  discriminants), such as
            --    type Square_Matrix (Size : Natural) is
            --      new Matrix (Rows => Size, Columns => Size);
            --  delegates here to Matrix'Put_Image (S, Matrix (V)), which uses
            --  the parent type's discriminant names and count (Rows, Columns)
            --  rather than the derived type's (Size). An untagged derived
            --  type cannot introduce new non-discriminant components, so the
            --  delegation is correct for the components; only the discriminant
            --  mapping is lost.

            declare
               Parent_Type : constant Entity_Id := Base_Type (Etype (Btyp));
            begin
               Append_To (Stms,
                 Make_Attribute_Reference (Loc,
                 Prefix         => New_Occurrence_Of (Parent_Type, Loc),
                 Attribute_Name => Name_Put_Image,
                 Expressions    => New_List (
                                     Make_Identifier (Loc, Name_S),
                                     Make_Type_Conversion (Loc,
                                       Subtype_Mark => New_Occurrence_Of
                                                         (Parent_Type, Loc),
                                       Expression => Make_Identifier
                                                       (Loc, Name_V)))));
            end;

         else
            Append_To (Stms,
              Make_Procedure_Call_Statement (Loc,
                Name => New_Occurrence_Of (RTE (RE_Record_Before), Loc),
                Parameter_Associations => New_List
                  (Make_Identifier (Loc, Name_S))));

            --  Generate Put_Images for the discriminants of the type

            declare
               Discrim_Specs : List_Id :=
                 Discriminant_Specifications (Type_Decl);
               Partial_View  : Entity_Id;
            begin
               if Present (First (Discrim_Specs))
                 and then Ekind (Defining_Identifier (First (Discrim_Specs)))
                            = E_Void
               then
                  --  If the known discriminant part is repeated for the
                  --  completion of a private type declaration, then the
                  --  second copy is (by design) not analyzed. So we'd better
                  --  use the first copy instead.

                  Partial_View := Incomplete_Or_Partial_View
                                    (Defining_Identifier (Type_Decl),
                                     Partial_Only => True);

                  pragma Assert (Ekind (Partial_View) in
                                 E_Private_Type
                                   | E_Limited_Private_Type
                                   | E_Record_Type_With_Private);

                  Discrim_Specs :=
                    Discriminant_Specifications (Parent (Partial_View));

                  pragma Assert (Present (First (Discrim_Specs)));
                  pragma Assert
                    (Ekind (Defining_Identifier (First (Discrim_Specs)))
                       /= E_Void);
               end if;

               Append_List_To
                 (Stms, Make_Component_Attributes (Discrim_Specs));
            end;

            Rdef := Type_Definition (Type_Decl);

            --  In the record extension case, the components we want are to be
            --  found in the extension (although we have to process the
            --  _Parent component to find inherited components).

            if Nkind (Rdef) = N_Derived_Type_Definition then
               Rdef := Record_Extension_Part (Rdef);
            end if;

            if Present (Component_List (Rdef)) then
               Append_List_To (Stms,
                 Make_Component_List_Attributes (Component_List (Rdef)));
            end if;

            Append_To (Stms,
              Make_Procedure_Call_Statement (Loc,
                Name => New_Occurrence_Of (RTE (RE_Record_After), Loc),
                Parameter_Associations => New_List
                  (Make_Identifier (Loc, Name_S))));
         end if;

         Pnam := Make_Put_Image_Name (Loc, Btyp);
         Build_Imaginal_Proc
           (Attribute_Put_Image, Loc, Btyp, Decl, Pnam, Stms, Use_Formatter);

      else
         --  To_String path

         if not (Use_Formatter and then Put_Image_Enabled (Btyp)) then
            Build_Fallback_Body;
         else
            declare
               Type_Name : constant String_Id := Formatter_Type_Name (Btyp);
            begin
               if Is_Null_Record_Type (Btyp, Ignore_Privacy => True)
                 and then No (Find_Aspect (Btyp, Aspect_To_String,
                                          Or_Rep_Item => True))
               then
                  --  Empty record: Open_Record + Close

                  Append_To (Stms,
                    Make_Procedure_Call_Statement (Loc,
                      Name => New_Occurrence_Of (RTE (RE_Open_Record), Loc),
                      Parameter_Associations => New_List (
                        Make_Identifier (Loc, Name_F),
                        Make_Identifier (Loc, Name_S),
                        Make_String_Literal (Loc, Type_Name),
                        New_Occurrence_Of
                          (RTE (RE_Default_Parameters), Loc))));

                  Append_To (Stms,
                    Make_Procedure_Call_Statement (Loc,
                      Name => New_Occurrence_Of (RTE (RE_Close), Loc),
                      Parameter_Associations => New_List (
                        Make_Identifier (Loc, Name_F),
                        Make_Identifier (Loc, Name_S))));

               elsif Is_Derived_Type (Btyp)
                   and then
                     (not Is_Tagged_Type (Btyp)
                      or else Is_Null_Extension (Btyp))
               then
                  --  Known limitation: same as for Put_Image above. An
                  --  untagged derived type whose discriminants constrain
                  --  those of the parent (possibly with fewer discriminants)
                  --  delegates to the parent type's To_String, which uses
                  --  the parent's discriminant names and count rather than
                  --  those of the derived type.
                  --  Derived with no new components: delegate to parent type
                  --  using To_String if the parent supports it, otherwise
                  --  fall back to Put_Image (same condition as for
                  --  components).

                  declare
                     Parent_Type : constant Entity_Id :=
                       Base_Type (Etype (Btyp));
                  begin
                     if Has_To_String_Support (Parent_Type) then
                        declare
                           --  exp_attr.adb forces tagged To_String calls
                           --  to dispatch by converting V to
                           --  Parent_Type'Class, unless the conversion is
                           --  marked Is_Expanded_Super. A plain conversion
                           --  to Parent_Type would still carry Btyp's tag,
                           --  so the forced class-wide conversion would
                           --  dispatch straight back to this same body.
                           --  Use a nondispatching conversion of V to
                           --  Parent_Type instead, exactly as
                           --  Make_Component_List_Attributes does for the
                           --  _parent component, to get a nondispatching
                           --  call.

                           V_Arg : constant Node_Id :=
                             (if Is_Tagged_Type (Btyp) then
                                Make_Nondispatching_Ancestor_Value
                                  (Parent_Type)
                              else
                                Make_Type_Conversion (Loc,
                                  Subtype_Mark =>
                                    New_Occurrence_Of (Parent_Type, Loc),
                                  Expression =>
                                    Make_Identifier (Loc, Name_V)));
                        begin
                           Append_To (Stms,
                             Make_Attribute_Reference (Loc,
                               Prefix         =>
                                 New_Occurrence_Of (Parent_Type, Loc),
                               Attribute_Name => Name_To_String,
                               Expressions    => New_List (
                                 Make_Identifier (Loc, Name_F),
                                 Make_Identifier (Loc, Name_S),
                                 V_Arg)));
                        end;
                     else
                        Append_To (Stms,
                          Make_Attribute_Reference (Loc,
                            Prefix         =>
                              New_Occurrence_Of (Parent_Type, Loc),
                            Attribute_Name => Name_Put_Image,
                            Expressions    => New_List (
                              Make_Identifier (Loc, Name_S),
                              Make_Type_Conversion (Loc,
                                Subtype_Mark =>
                                  New_Occurrence_Of (Parent_Type, Loc),
                                Expression =>
                                  Make_Identifier (Loc, Name_V)))));
                     end if;
                  end;

               else
                  --  Full traversal with formatter protocol

                  Append_To (Stms,
                    Make_Procedure_Call_Statement (Loc,
                      Name => New_Occurrence_Of (RTE (RE_Open_Record), Loc),
                      Parameter_Associations => New_List (
                        Make_Identifier (Loc, Name_F),
                        Make_Identifier (Loc, Name_S),
                        Make_String_Literal (Loc, Type_Name),
                        New_Occurrence_Of
                          (RTE (RE_Default_Parameters), Loc))));

                  declare
                     Discrim_Specs : List_Id :=
                       Discriminant_Specifications (Type_Decl);
                     Partial_View  : Entity_Id;
                  begin
                     if Present (First (Discrim_Specs))
                       and then
                         Ekind (Defining_Identifier (First (Discrim_Specs)))
                           = E_Void
                     then
                        Partial_View := Incomplete_Or_Partial_View
                                          (Defining_Identifier (Type_Decl),
                                           Partial_Only => True);

                        pragma Assert (Ekind (Partial_View) in
                                       E_Private_Type
                                         | E_Limited_Private_Type
                                         | E_Record_Type_With_Private);

                        Discrim_Specs :=
                          Discriminant_Specifications (Parent (Partial_View));

                        pragma Assert (Present (First (Discrim_Specs)));
                        pragma Assert
                          (Ekind (Defining_Identifier (First (Discrim_Specs)))
                             /= E_Void);
                     end if;

                     Append_List_To (Stms,
                       Make_Component_Attributes (Discrim_Specs));
                  end;

                  Rdef := Type_Definition (Type_Decl);

                  if Nkind (Rdef) = N_Derived_Type_Definition then
                     Rdef := Record_Extension_Part (Rdef);
                  end if;

                  if Present (Component_List (Rdef)) then
                     Append_List_To (Stms,
                       Make_Component_List_Attributes (Component_List (Rdef)));
                  end if;

                  Append_To (Stms,
                    Make_Procedure_Call_Statement (Loc,
                      Name => New_Occurrence_Of (RTE (RE_Close), Loc),
                      Parameter_Associations => New_List (
                        Make_Identifier (Loc, Name_F),
                        Make_Identifier (Loc, Name_S))));
               end if;
            end;

         end if;  --  Use_Formatter and then Put_Image_Enabled

         Pnam := Make_To_String_Name (Loc, Btyp);
         Build_Imaginal_Proc
           (Attribute_To_String, Loc, Btyp, Decl, Pnam, Stms, Use_Formatter);
      end if;
   end Build_Record_Imaginal_Procedure;

   -------------------------
   -- Type_Uses_Formatter --
   -------------------------

   function Type_Uses_Formatter (Typ : Entity_Id) return Boolean is
      Anc_Typ : Entity_Id;

   begin
      --  If Typ's own unit is the one actually currently being analyzed
      --  (Current_Sem_Unit), that unit's own analysis may still be in
      --  progress -- Sem.Semantics only captures a unit's own effective
      --  Ada_Version once that unit's analysis completes, so this
      --  invocation's live Ada_Version is used directly here; it
      --  already correctly reflects a local configuration pragma of
      --  Typ's own unit, if any. This is deliberately Current_Sem_Unit,
      --  not In_Extended_Main_Code_Unit: the latter also holds for the
      --  main unit's own separate spec, its subunits, and instantiation
      --  copies, none of which are necessarily the unit live right now,
      --  and each of which -- being a distinct unit from Typ's
      --  perspective -- may already have its own Unit_Ada_Version
      --  captured, possibly differing from whatever is live at the
      --  moment this function happens to run.
      --
      --  Otherwise Typ's unit is some other, already-analyzed unit:
      --  Ada's visibility rules guarantee it has already been fully
      --  analyzed within this same compilation before Typ could be
      --  referenced here, so Lib.Unit_Ada_Version's in-memory lookup
      --  (captured once that analysis completed; see Sem.Semantics)
      --  already reflects its own local configuration pragma, if any.
      --  This matters even when Typ is not itself a derived type: its
      --  own predefined To_String primitive gets rebuilt here too (as
      --  part of freezing Typ while processing some other, unrelated
      --  unit that needs it frozen), and that rebuild must agree with
      --  whichever profile Typ's own unit actually uses.

      if Get_Source_Unit (Typ) = Current_Sem_Unit then
         if Is_Enabled (Feature_To_String) then
            return True;
         end if;

      elsif Is_Enabled_In_Unit (Feature_To_String, Get_Source_Unit (Typ)) then
         return True;
      end if;

      --  Ancestor fallback: once an ancestor's own primitive commits to
      --  the formatter, every descendant's own primitive must conform
      --  to remain a legal override of the same dispatch-table slot,
      --  regardless of the descendant's own extensions level. Recurse
      --  on the ancestor type itself (rather than inspecting whatever
      --  formal type its own, possibly-just-rebuilt primitive happens
      --  to have right now), so this always reflects what the
      --  ancestor's status ought to be, by the same rules.

      --  Deliberately does not also consult Typ's own implemented
      --  interfaces here: a type deriving from a non-formatter
      --  concrete ancestor while separately implementing an interface
      --  whose own To_String primitive already committed to the
      --  formatter can therefore end up with a mismatched profile on
      --  that interface's dispatch slot. Folding interfaces into this
      --  decision (mirroring the ancestor case above) is not by
      --  itself sufficient to fix that: the predefined-primitive
      --  dispatch-table slots for such a type are not correctly
      --  populated with the type's own newly-built primitive in the
      --  first place (confirmed independently of this function, by
      --  inspecting -gnatDG output for a type combining a non-
      --  formatter ancestor with a formatter interface), so a type's
      --  own primitive silently stays unreachable through either
      --  slot regardless of what this function returns. This is a
      --  known gap, deferred pending investigation of that separate
      --  dispatch-table issue.

      if not Is_Derived_Type (Typ) then
         return False;
      end if;

      Anc_Typ := Base_Type (Etype (Typ));

      if No (Find_Optional_Prim_Op (Anc_Typ, TSS_To_String)) then
         return False;
      end if;

      return Type_Uses_Formatter (Anc_Typ);
   end Type_Uses_Formatter;

   ------------------------------
   -- Is_Formatter_Class_Type --
   ------------------------------

   function Is_Formatter_Class_Type (Typ : Entity_Id) return Boolean is
      --  Checked by name/scope, rather than by comparing against
      --  Class_Wide_Type (RTE (RE_Root_Formatter_Type)): RTE
      --  unconditionally loads its unit if not already loaded, which
      --  would otherwise pull Ada.Strings.Text_Formatters (and its own
      --  dependencies) into the closure of any caller of this function,
      --  even one that never uses -gnatX0 anywhere. Typ is always an
      --  already-resolved Etype of some existing formal/actual, so if
      --  it genuinely is Root_Formatter_Type'Class, that unit is
      --  already loaded as a side effect of whatever declared Typ in
      --  the first place.

      Root       : constant Entity_Id := Root_Type (Typ);
      Root_Scope : constant Entity_Id := Scope (Root);

   begin
      return Present (Root_Scope)
        and then Present (Scope (Root_Scope))
        and then Is_RTU (Scope (Root_Scope), Ada_Strings)
        and then Chars (Root_Scope) = Name_Find ("text_formatters");
   end Is_Formatter_Class_Type;

   ----------------------------
   -- Build_Imaginal_Profile --
   ----------------------------

   function Build_Imaginal_Profile
     (Attr          : Image_Attribute_Id;
      Loc           : Source_Ptr;
      Typ           : Entity_Id;
      Use_Formatter : Boolean) return List_Id
   is
      Result : constant List_Id := New_List;
   begin
      --  For To_String, prepend F : in out Root_Formatter_Type'Class
      --  when Use_Formatter, or F : in out Root_Buffer_Type'Class
      --  otherwise. Root_Buffer_Type is used when Use_Formatter is
      --  False because it is already in the dependency closure (it is
      --  needed for the S parameter below), keeping
      --  Ada.Strings.Text_Formatters out of the closure of units
      --  compiled without -gnatX0. All tagged types are passed by
      --  reference with identical calling convention, so the
      --  substitution is ABI-safe even when extension-mode code
      --  dispatches through this slot to a non-extension type's body.
      --  See Type_Uses_Formatter's doc for how callers decide
      --  Use_Formatter.

      if Attr = Attribute_To_String then
         Append_To (Result,
           Make_Parameter_Specification (Loc,
             Defining_Identifier => Make_Defining_Identifier (Loc, Name_F),
             In_Present          => True,
             Out_Present         => True,
             Parameter_Type      =>
               New_Occurrence_Of
                 (Class_Wide_Type
                    (RTE (if Use_Formatter
                          then RE_Root_Formatter_Type
                          else RE_Root_Buffer_Type)), Loc)));
      end if;

      --  S : in out Root_Buffer_Type'Class

      Append_To (Result,
        Make_Parameter_Specification (Loc,
          Defining_Identifier => Make_Defining_Identifier (Loc, Name_S),
          In_Present          => True,
          Out_Present         => True,
          Parameter_Type      =>
            New_Occurrence_Of
              (Class_Wide_Type (RTE (RE_Root_Buffer_Type)), Loc)));

      --  V : Typ

      Append_To (Result,
        Make_Parameter_Specification (Loc,
          Defining_Identifier => Make_Defining_Identifier (Loc, Name_V),
          Parameter_Type      => New_Occurrence_Of (Typ, Loc)));

      return Result;
   end Build_Imaginal_Profile;

   -------------------------
   -- Build_Imaginal_Proc --
   -------------------------

   procedure Build_Imaginal_Proc
     (Attr          : Image_Attribute_Id;
      Loc           : Source_Ptr;
      Typ           : Entity_Id;
      Decl          : out Node_Id;
      Pnam          : Entity_Id;
      Stms          : List_Id;
      Use_Formatter : Boolean)
   is
      Spec : constant Node_Id :=
        Make_Procedure_Specification (Loc,
          Defining_Unit_Name       => Pnam,
          Parameter_Specifications =>
            Build_Imaginal_Profile (Attr, Loc, Typ, Use_Formatter));
   begin
      Decl :=
        Make_Subprogram_Body (Loc,
          Specification              => Spec,
          Declarations               => Empty_List,
          Handled_Statement_Sequence =>
            Make_Handled_Sequence_Of_Statements (Loc,
              Statements => Stms));
   end Build_Imaginal_Proc;

   ----------------------------------
   -- Build_Unknown_Put_Image_Call --
   ----------------------------------

   function Build_Unknown_Put_Image_Call (N : Node_Id) return Node_Id is
      Loc    : constant Source_Ptr := Sloc (N);
      Sink   : constant Node_Id    := First (Expressions (N));
      Lib_RE : constant RE_Id      := RE_Put_Image_Unknown;
      Libent : constant Entity_Id  := RTE (Lib_RE);
   begin
      return
        Make_Procedure_Call_Statement (Loc,
          Name => New_Occurrence_Of (Libent, Loc),
          Parameter_Associations => New_List (
            Relocate_Node (Sink),
            Make_String_Literal (Loc,
              Formatter_Type_Name (Entity (Prefix (N))))));
   end Build_Unknown_Put_Image_Call;

   --------------------------
   -- Formatter_Type_Name --
   --------------------------

   function Formatter_Type_Name (Typ : Entity_Id) return String_Id is
   begin
      --  Matches the established convention for a discarded name
      --  elsewhere in the compiler (Ada.Exceptions.Exception_Name,
      --  Ada.Tags.Expanded_Name): an empty string, not a placeholder
      --  phrase.

      if Global_Discard_Names or else Discard_Names (Typ) then
         Start_String;
         return End_String;
      else
         return Fully_Qualified_Name_String (Typ, Append_NUL => False);
      end if;
   end Formatter_Type_Name;

   -----------------------
   -- Put_Image_Enabled --
   -----------------------

   function Put_Image_Enabled (Typ : Entity_Id) return Boolean is
   begin
      --  If this function returns False for a non-scalar type Typ, then
      --    a) calls to Typ'Image will result in calls to
      --       System.Put_Images.Put_Image_Unknown to generate the image.
      --    b) If Typ is a tagged type, then similarly the implementation
      --       of Typ's Put_Image procedure will call Put_Image_Unknown
      --       and will ignore its formal parameter of type Typ.
      --       Note that Typ will still have a Put_Image procedure
      --       in this case, albeit one with a simplified implementation.
      --
      --  The name "Sink" here is a short nickname for
      --  "Ada.Strings.Text_Buffers.Root_Buffer_Type".
      --

      --  Put_Image does not work for Remote_Types. We check the containing
      --  package, rather than the type itself, because we want to include
      --  types in the private part of a Remote_Types package.

      if Is_Remote_Types (Scope (Typ))
        or else Is_Remote_Call_Interface (Typ)
      then
         return False;
      end if;

      --  No sense in generating code for Put_Image if there are errors. This
      --  avoids certain cascade errors.

      if Total_Errors_Detected > 0 then
         return False;
      end if;

      --  If type Sink is unavailable in this runtime, disable Put_Image
      --  altogether.

      if No_Run_Time_Mode or else not RTE_Available (RE_Root_Buffer_Type) then
         return False;
      end if;

      if Is_Tagged_Type (Typ) then
         if Is_Class_Wide_Type (Typ) then
            return Put_Image_Enabled (Find_Specific_Type (Base_Type (Typ)));
         elsif Present (Find_Aspect (Typ, Aspect_Put_Image,
                                     Or_Rep_Item => True))
         then
            null;
         elsif Is_Derived_Type (Typ) then
            return Put_Image_Enabled (Etype (Base_Type (Typ)));
         elsif Is_Predefined_Unit (Get_Code_Unit (Typ)) then
            return False;
         end if;
      end if;

      --  ???Disable Put_Image on type Root_Buffer_Type declared in
      --  Ada.Strings.Text_Buffers. Note that we can't call Is_RTU on
      --  Ada_Strings_Text_Buffers, because it's not known yet (we might be
      --  compiling it). But this is insufficient to allow support for tagged
      --  predefined types.

      declare
         Parent_Scope : constant Entity_Id := Scope (Scope (Typ));
      begin
         if Present (Parent_Scope)
           and then Is_RTU (Parent_Scope, Ada_Strings)
           and then Chars (Scope (Typ)) = Name_Find ("text_buffers")
         then
            return False;
         end if;
      end;

      --  Disable for CPP types, because the components are unavailable on the
      --  Ada side.

      if Is_Tagged_Type (Typ)
        and then Convention (Typ) = Convention_CPP
        and then Is_CPP_Class (Root_Type (Typ))
      then
         return False;
      end if;

      --  Disable for unchecked unions, because there is no way to know the
      --  discriminant value, and therefore no way to know which components
      --  should be printed.

      if Is_Unchecked_Union (Typ) then
         return False;
      end if;

      return True;
   end Put_Image_Enabled;

   ---------------------------
   -- Has_To_String_Support --
   ---------------------------

   function Has_To_String_Support (Typ : Entity_Id) return Boolean is
      U_Type   : constant Entity_Id := Underlying_Type (Base_Type (Typ));
      Base_Typ : constant Entity_Id := Base_Type (Typ);
   begin
      if Is_Elementary_Type (U_Type) then

         --  A user-defined To_String, given via an attribute
         --  definition clause (see Sem_Ch13), is installed as a real
         --  TSS and is not subject to the default protocol's
         --  representation limits checked below; it is unaffected by
         --  those limits regardless of the type's own size or scale.
         --  This lookup cannot mistake the lazily-built default body
         --  for a supported elementary type for a user-defined one:
         --  that default body is cached via Cached_Attribute_Ops
         --  (see Expand_N_Attribute_Reference), not installed as a
         --  TSS.

         if Present (TSS (Base_Typ, TSS_To_String)) then
            return True;
         end if;

         --  Fixed-point types whose small fits in the Put_Fixed_Point_N
         --  integer size, floating-point types no wider than 64 bits,
         --  and signed/modular integer types whose true minimum size
         --  (per Minimum_Size, immune to inflation by an explicit Size
         --  clause) fits within
         --  Standard_Long_Long_Long_Integer_Size, have full formatter
         --  support. Those that do not fit, and have no user-defined
         --  To_String either, fall back to Put_Image silently (an
         --  explicit To_String reference on such a type emits a
         --  compile-time error). All other elementary types have
         --  working formatter support.

         if Is_Fixed_Point_Type (U_Type) then
            return Fixed_Point_Scale_Fits (U_Type);
         elsif Is_Floating_Point_Type (U_Type) then
            return Float_Size_Fits (U_Type);
         elsif Is_Signed_Integer_Type (U_Type)
           or else Is_Modular_Integer_Type (U_Type)
         then
            return Integer_Size_Fits (U_Type);
         else
            return True;
         end if;
      end if;

      --  Unchecked unions have no way to determine the active variant at
      --  run time, so component traversal is impossible.

      if Is_Unchecked_Union (U_Type) then
         return False;
      end if;

      --  'Super to an interface is unconditionally illegal (see the
      --  Attribute_Super legality check in sem_attr.adb), so an
      --  interface ancestor can never actually be reached through the
      --  nondispatching parent call this function's callers use to
      --  delegate To_String. Fall back to Put_Image instead of
      --  reporting support that can't be honored.

      if Is_Interface (Base_Typ) then
         return False;
      end if;

      --  For composite types, exp_ch3 does not generate TSS_To_String for
      --  predefined or internal units (to avoid cyclic dependencies in the
      --  runtime), so fall back to Put_Image for such component types.

      if Is_Internal_Unit (Get_Code_Unit (Base_Typ)) then
         return False;
      end if;

      --  The following is only a concern for tagged types: they alone have
      --  a fixed dispatching To_String slot, established once when the
      --  type was compiled, whose profile depends on -gnatX0 at that time.
      --  Untagged composites have no such slot; Primitive_Operations is not
      --  even defined for a plain (non-subtype) array type, so this check
      --  must not run for them.

      if Is_Tagged_Type (Base_Typ) then

         --  If Base_Typ's To_String dispatch slot uses Root_Buffer_Type'
         --  Class as the F formal (i.e., Type_Uses_Formatter is False),
         --  passing a Root_Formatter_Type'Class argument would be a type
         --  error. Return False so the caller falls back to Put_Image
         --  instead. Uses Type_Uses_Formatter (rather than inspecting
         --  Base_Typ's own, possibly just-rebuilt primitive directly)
         --  so this agrees with Build_Imaginal_Profile and
         --  Build_Record_Imaginal_Procedure in a mixed-extensions
         --  hierarchy.

         if No (Find_Optional_Prim_Op (Base_Typ, TSS_To_String)) then

            --  No To_String_Op at all means the runtime has no slot for
            --  it (see To_String_Predef_Slot_Supported), so fall back
            --  to Put_Image, same as the mismatched-profile case below.

            return False;
         end if;

         return Type_Uses_Formatter (Base_Typ);
      end if;

      return True;
   end Has_To_String_Support;

   -------------------------
   -- Make_Put_Image_Name --
   -------------------------

   function Make_Put_Image_Name
     (Loc : Source_Ptr; Typ : Entity_Id) return Entity_Id
   is
      Sname : Name_Id;
   begin
      --  For tagged types, we are dealing with a TSS associated with the
      --  declaration, so we use the standard primitive function name. For
      --  other types, generate a local TSS name since we are generating
      --  the subprogram at the point of use.

      if Is_Tagged_Type (Typ) then
         Sname := Make_TSS_Name (Typ, TSS_Put_Image);
      else
         Sname := Make_TSS_Name_Local (Typ, TSS_Put_Image);
      end if;

      return Make_Defining_Identifier (Loc, Sname);
   end Make_Put_Image_Name;

   -------------------------
   -- Make_To_String_Name --
   -------------------------

   function Make_To_String_Name
     (Loc : Source_Ptr; Typ : Entity_Id) return Entity_Id
   is
      Sname : Name_Id;
   begin
      --  Same logic as Make_Put_Image_Name: canonical TSS name for tagged
      --  types (generated once at the declaration point), local name for
      --  untagged types (generated on demand at point of use).

      if Is_Tagged_Type (Typ) then
         Sname := Make_TSS_Name (Typ, TSS_To_String);
      else
         Sname := Make_TSS_Name_Local (Typ, TSS_To_String);
      end if;

      return Make_Defining_Identifier (Loc, Sname);
   end Make_To_String_Name;

   -------------------------------
   -- Image_Must_Call_Put_Image --
   -------------------------------

   function Image_Must_Call_Put_Image (N : Node_Id) return Boolean is
   begin
      if Ada_Version < Ada_2022 then
         return False;
      end if;

      --  In Ada 2022, T'Image calls T'Put_Image if there is an explicit
      --  (or inherited) aspect_specification for Put_Image, or if
      --  U_Type'Image is illegal in pre-2022 versions of Ada.

      declare
         U_Type : constant Entity_Id := Underlying_Type (Entity (Prefix (N)));
      begin
         if Has_Aspect (U_Type, Aspect_Put_Image)
           or else not Is_Scalar_Type (U_Type)
         then
            return True;
         end if;

         --  Deal with Itypes. One case where this is needed is for a
         --  fixed-point type with a Put_Image aspect specification.

         --  ??? Should we be checking for Itype case here, or in Has_Aspect?
         --  In other words, do we want to do what we are doing here for all
         --  aspects, not just for Put_Image?

         if Is_Itype (U_Type)
           and then Nkind (Associated_Node_For_Itype (U_Type)) in
                      N_Full_Type_Declaration | N_Subtype_Declaration
           and then Has_Aspect (Defining_Identifier
                                  (Associated_Node_For_Itype (U_Type)),
                                Aspect_Put_Image)
         then
            return True;
         end if;

         return False;
      end;
   end Image_Must_Call_Put_Image;

   ----------------------
   -- Build_Image_Call --
   ----------------------

   function Build_Image_Call (N : Node_Id) return Node_Id is
      --  For Typ'[[Wide_]Wide_]Image (X) generate:
      --
      --    S : Buffer_Type;
      --    U_Typ'Put_Image (S, X);
      --    [[Wide_[Wide_]]Get (S)
      --
      --  where U_Typ is the underlying type, as needed to bypass privacy.

      Loc   : constant Source_Ptr := Sloc (N);
      U_Typ : constant Entity_Id  := Underlying_Type (Entity (Prefix (N)));

      Sink_Entity : constant Entity_Id := Make_Temporary (Loc, 'S');

      Sink_Decl : constant Node_Id :=
        Make_Object_Declaration (Loc,
          Defining_Identifier => Sink_Entity,
          Object_Definition   =>
            New_Occurrence_Of (RTE (RE_Buffer_Type), Loc));

      Image_Prefix : constant Node_Id :=
        Duplicate_Subexpr (First (Expressions (N)));

      Put_Im : constant Node_Id :=
        Make_Attribute_Reference (Loc,
          Prefix         => New_Occurrence_Of (U_Typ, Loc),
          Attribute_Name => Name_Put_Image,
          Expressions    => New_List (
            New_Occurrence_Of (Sink_Entity, Loc),
            Image_Prefix));

      Get_Func_Id : constant RE_Id :=
        (case Get_Attribute_Id (Attribute_Name (N)) is
          when Attribute_Img             => RE_Get,
          when Attribute_Image           => RE_Get,
          when Attribute_Wide_Image      => RE_Wide_Get,
          when Attribute_Wide_Wide_Image => RE_Wide_Wide_Get,
          when others                    => raise Program_Error);

      Actions : List_Id;

   --  Start of processing for Build_Image_Call

   begin
      if Is_Class_Wide_Type (U_Typ) then
         Actions := New_List (Sink_Decl);

         Put_Specific_Type_Name_Qualifier (Loc,
           Stms              => Actions,
           Tagged_Obj        => Image_Prefix,
           Buffer_Name       => New_Occurrence_Of (Sink_Entity, Loc),
           Is_Interface_Type => Is_Interface (U_Typ));

         Append_To (Actions, Put_Im);

      else
         Actions := New_List (Sink_Decl, Put_Im);
      end if;

      Insert_Actions (N, Actions);

      return
        Make_Function_Call (Loc,
          Name => New_Occurrence_Of (RTE (Get_Func_Id), Loc),
          Parameter_Associations => New_List (
            New_Occurrence_Of (Sink_Entity, Loc)));
   end Build_Image_Call;

   --------------------------
   -- Build_To_String_Call --
   --------------------------

   function Build_To_String_Call (N : Node_Id) return Node_Id is
      --  For T'[[Wide_]Wide_]To_String [(F)] [(V)] generate:
      --
      --    S : Ada.Strings.Text_Buffers.Unbounded.Buffer_Type;
      --    F : Ada.Strings.Text_Formatters.Root_Formatter_Type'Class
      --          := Ada.Strings.Text_Formatters.Default_Formatter;
      --    U_Type'To_String (F, S, V);
      --    [[Wide_[Wide_]]Get (S)
      --
      --  F is a writable local copy so that the in-out formatter parameter
      --  can be passed to the procedure form. V is the prefix for object-
      --  prefix forms and the value argument for type-prefix forms.

      Loc  : constant Source_Ptr := Sloc (N);
      Pref : constant Node_Id    := Prefix (N);
      Exprs : constant List_Id   := Expressions (N);

      Ptyp : constant Entity_Id := Etype (Pref);
      U_Type : constant Entity_Id := Underlying_Type (Ptyp);

      Is_Type_Pfx : constant Boolean := not Is_Object_Prefix (Pref);
      --  Unlike Exp_Imgv's object-prefix Image attributes, which are
      --  rewritten early into the equivalent type-prefix form (see
      --  Rewrite_Object_Image), To_String's object-prefix and type-
      --  prefix forms both reach this point unnormalized, so the
      --  classification already done once in Sem_Attr, by
      --  Analyze_To_String_Function_Form, has to be repeated here.
      --  Normalizing early the same way Image does would remove this
      --  duplication; not done here to keep this change minimal.

      Fmt_Arg : constant Node_Id :=
        (if Is_Type_Pfx
           and then Present (Exprs)
           and then Present (Next (First (Exprs)))
         then First (Exprs)
         elsif not Is_Type_Pfx and then Present (Exprs)
         then First (Exprs)
         else Empty);

      Val_Node : constant Node_Id :=
        (if Is_Type_Pfx then
           (if Present (Exprs)
              and then Present (Next (First (Exprs)))
            then Relocate_Node (Next (First (Exprs)))
            else Relocate_Node (First (Exprs)))
         else Duplicate_Subexpr (Pref));

      Sink_Entity : constant Entity_Id := Make_Temporary (Loc, 'S');
      Sink_Decl   : constant Node_Id   :=
        Make_Object_Declaration (Loc,
          Defining_Identifier => Sink_Entity,
          Object_Definition   =>
            New_Occurrence_Of (RTE (RE_Buffer_Type), Loc));

      Get_Func_Id : constant RE_Id :=
        (case Get_Attribute_Id (Attribute_Name (N)) is
          when Attribute_To_String           => RE_Get,
          when Attribute_Wide_To_String      => RE_Wide_Get,
          when Attribute_Wide_Wide_To_String => RE_Wide_Wide_Get,
          when others                        => raise Program_Error);

      No_Support : constant Boolean :=
        No (Fmt_Arg) and then not To_String_Predef_Slot_Supported;
      --  True when no explicit formatter actual was given and the
      --  runtime predates To_String's dispatch table slot (Max_
      --  Predef_Prims = 16; see To_String_Predef_Slot_Supported), in
      --  which case Ada.Strings.Text_Formatters itself -- needed
      --  below to declare a local default formatter -- is not
      --  available either. Lower directly to the same placeholder/
      --  Put_Image fallback Exp_Attr's procedure form uses for such
      --  a runtime, instead of referencing formatter entities that do
      --  not exist. Deliberately not keyed off Has_To_String_Support
      --  (U_Type): U_Type may be a class-wide type reached through an
      --  interface view, whose own To_String support cannot be
      --  decided statically since it depends on the concrete type
      --  dispatched to at run time; the normal path below already
      --  handles that correctly by dispatching through U_Type'To_
      --  String. When an explicit formatter actual is given, it is
      --  reused as-is below with no need to declare a local default
      --  formatter, so none of this applies.

   --  Start of processing for Build_To_String_Call

   begin
      if No_Support then
         declare
            Put_Im : Node_Id;
         begin
            if Is_Tagged_Type (U_Type) then

               --  Val_Node's value is unused by the placeholder below,
               --  but it may have side effects (e.g. a function call
               --  for an object-prefix reference); force its
               --  evaluation via a discarded constant so those still
               --  happen exactly once, the same as Exp_Attr's own
               --  Remove_Side_Effects call for this fallback.

               Put_Im :=
                 Make_Procedure_Call_Statement (Loc,
                   Name =>
                     New_Occurrence_Of (RTE (RE_Put_Image_Unknown), Loc),
                   Parameter_Associations => New_List (
                     New_Occurrence_Of (Sink_Entity, Loc),
                     Make_String_Literal (Loc,
                       Formatter_Type_Name (U_Type))));

               Insert_Actions (N, New_List (
                 Make_Object_Declaration (Loc,
                   Defining_Identifier => Make_Temporary (Loc, 'D'),
                   Constant_Present    => True,
                   Object_Definition   => New_Occurrence_Of (U_Type, Loc),
                   Expression          => Val_Node),
                 Sink_Decl,
                 Put_Im));

            else
               Put_Im :=
                 Make_Attribute_Reference (Loc,
                   Prefix         => New_Occurrence_Of (U_Type, Loc),
                   Attribute_Name => Name_Put_Image,
                   Expressions    => New_List (
                     New_Occurrence_Of (Sink_Entity, Loc),
                     Val_Node));

               Insert_Actions (N, New_List (Sink_Decl, Put_Im));
            end if;
         end;

         return
           Make_Function_Call (Loc,
             Name => New_Occurrence_Of (RTE (Get_Func_Id), Loc),
             Parameter_Associations => New_List (
               New_Occurrence_Of (Sink_Entity, Loc)));
      end if;

      declare
         --  When an explicit formatter actual is given, it is passed to
         --  the generated call as itself, not copied into a local
         --  temporary. To_String's F parameter is in out, and formatter
         --  primitives mutate self state (nesting depth, counters,
         --  options); passing the actual directly means the call
         --  operates on the caller's own object, so those mutations are
         --  visible after the call, same as calling any other in-out
         --  procedure. Only the implicit Default_Formatter needs a
         --  local copy, since it is a constant and constants cannot be
         --  passed as in-out actuals.

         Fmt_Entity : constant Entity_Id := Make_Temporary (Loc, 'F');
         Fmt_Decl   : constant List_Id   :=
           (if Present (Fmt_Arg)
            then New_List
            else New_List (
              Make_Object_Declaration (Loc,
                Defining_Identifier => Fmt_Entity,
                Object_Definition   =>
                  New_Occurrence_Of
                    (Class_Wide_Type (RTE (RE_Root_Formatter_Type)), Loc),
                Expression          =>
                  New_Occurrence_Of (RTE (RE_Default_Formatter), Loc))));

         Fmt_Actual : constant Node_Id :=
           (if Present (Fmt_Arg)
            then Relocate_Node (Fmt_Arg)
            else New_Occurrence_Of (Fmt_Entity, Loc));

         TS_Call : constant Node_Id :=
           Make_Attribute_Reference (Loc,
             Prefix         => New_Occurrence_Of (U_Type, Loc),
             Attribute_Name => Name_To_String,
             Expressions    => New_List (
               Fmt_Actual,
               New_Occurrence_Of (Sink_Entity, Loc),
               Val_Node));

         Actions : constant List_Id := New_List (Sink_Decl);

      begin
         Append_List_To (Actions, Fmt_Decl);
         Append_To (Actions, TS_Call);

         Insert_Actions (N, Actions);
         return
           Make_Function_Call (Loc,
             Name                   =>
               New_Occurrence_Of (RTE (Get_Func_Id), Loc),
             Parameter_Associations =>
               New_List (New_Occurrence_Of (Sink_Entity, Loc)));
      end;
   end Build_To_String_Call;

   ----------------------------
   -- Preload_Imaginal_Types --
   ----------------------------

   Preload_Buffer_Type_Done : Boolean := False;
   --  True if Preload_Imaginal_Types has already preloaded
   --  Root_Buffer_Type; no need to do that again in that case.

   Preload_Formatter_Type_Done : Boolean := False;
   --  Likewise for Root_Formatter_Type. Tracked separately from
   --  Preload_Buffer_Type_Done: a partition can mix non-extension
   --  and extension-enabled tagged units, and whichever kind is
   --  analyzed first must not stop a later unit of the *other* kind
   --  from getting its own preload attempted. A single combined
   --  flag would let an early non-extension unit (which only ever
   --  needs Root_Buffer_Type) mark the whole operation done, so a
   --  later extension-enabled unit's own Root_Formatter_Type preload
   --  would never be attempted at all.

   Debug_Unit_Walk : Boolean renames Debug_Flag_Dot_WW;

   procedure Preload_Imaginal_Types (Compilation_Unit : Node_Id) is
      Ignore : Entity_Id;
   begin
      if Preload_Buffer_Type_Done and then Preload_Formatter_Type_Done then
         return;
      end if;

      --  We can't call RTE (RE_Root_Buffer_Type) for predefined units because
      --  it would introduce cyclic dependences (e.g. the unit that declares
      --  Root_Buffer_Type, and everything it depends on). The In_Predefined_
      --  Unit guard handles this; No_Run_Time_Mode covers bare-board targets
      --  where these packages do not exist at all.
      --
      --  Tagged_Seen guards the preloading so that units with no tagged
      --  types (including the compiler's own Ada sources) do not acquire
      --  unnecessary dependencies on Ada.Strings.Text_Buffers. The scanner
      --  sets Tagged_Seen for the "tagged" and "interface" keywords; the
      --  parser sets it for record extensions and private extensions. Every
      --  type that gets a dispatch table and therefore a To_String TSS will
      --  trigger Tagged_Seen, making it a reliable indicator. The earlier
      --  concern about lazy-loading Ada.Strings.Text_Formatters at freeze no
      --  longer applies: non-extension TSS specs now use Root_Buffer_Type for
      --  their F parameter (see Build_Imaginal_Profile), so Text_Formatters
      --  is not referenced at freeze time for non-extension units.

      if not In_Predefined_Unit (Cunit (Main_Unit))
        and then not In_Predefined_Unit (Compilation_Unit)
        and then Tagged_Seen
        and then not No_Run_Time_Mode
      then
         --  Don't do it if type Root_Buffer_Type is unavailable in the
         --  runtime.

         if not Preload_Buffer_Type_Done then
            Preload_Buffer_Type_Done := True;

            if RTE_Available (RE_Root_Buffer_Type) then
               if Debug_Unit_Walk then
                  Write_Line ("Preload_Imaginal_Types: ");
                  Write_Unit_Info
                    (Get_Cunit_Unit_Number (Compilation_Unit),
                     Unit (Compilation_Unit));
               end if;

               Ignore := RTE (RE_Root_Buffer_Type);
            end if;
         end if;

         --  Preload Root_Formatter_Type only for extension-mode units.
         --  Non-extension units use Root_Buffer_Type for the F parameter
         --  in their To_String TSS specs (see Build_Imaginal_Profile), so
         --  there is no risk of a lazy load of Ada.Strings.Text_Formatters
         --  at freeze time for those units.

         if not Preload_Formatter_Type_Done
           and then Is_Enabled (Feature_To_String)
         then
            Preload_Formatter_Type_Done := True;

            if RTE_Available (RE_Root_Formatter_Type) then
               Ignore := RTE (RE_Root_Formatter_Type);
            end if;
         end if;
      end if;
   end Preload_Imaginal_Types;

   --------------
   -- To_Upper --
   --------------

   function To_Upper (S : String) return String is
   begin
      return Result : String := S do
         for Char of Result loop
            Char := Fold_Upper (Char);
         end loop;
      end return;
   end To_Upper;

   -------------------------
   -- Put_Image_Base_Type --
   -------------------------

   function Put_Image_Base_Type (E : Entity_Id) return Entity_Id is
   begin
      if Is_Array_Type (E) and then Is_First_Subtype (E) then
         return E;
      elsif Is_Private_Type (Base_Type (E)) and not Is_Private_Type (E) then
         return Implementation_Base_Type (E);
      elsif Is_Mutably_Tagged_CW_Equivalent_Type (E) then
         return Get_Corresponding_Mutably_Tagged_Type_If_Present (E);
      else
         return Base_Type (E);
      end if;
   end Put_Image_Base_Type;

   --------------------------------------
   -- Put_Specific_Type_Name_Qualifier --
   --------------------------------------

   procedure Put_Specific_Type_Name_Qualifier
     (Loc               : Source_Ptr;
      Stms              : List_Id;
      Tagged_Obj        : Node_Id;
      Buffer_Name       : Node_Id;
      Is_Interface_Type : Boolean)
   is
      Tag_Node : Node_Id;
   begin
      if Is_Interface_Type then
         Tag_Node :=
           Make_Explicit_Dereference (Loc,
             Unchecked_Convert_To (RTE (RE_Tag_Ptr),
               Make_Attribute_Reference (Loc,
                 Prefix => New_Copy_Tree (Tagged_Obj),
                 Attribute_Name => Name_Address)));
      else
         Tag_Node :=
           Make_Attribute_Reference (Loc,
             Prefix         => New_Copy_Tree (Tagged_Obj),
             Attribute_Name => Name_Tag);
      end if;

      Append_To (Stms,
                 Put_String_Exp_To_Buffer (Loc,
                   String_Exp =>
                     Make_Function_Call (Loc,
                       Name => New_Occurrence_Of
                                 (RTE (RE_Wide_Wide_Expanded_Name), Loc),
                       Parameter_Associations => New_List (Tag_Node)),
                   Buffer_Name => Buffer_Name,
                   Wide_Wide => True));

      Append_To (Stms,
                 Put_String_Exp_To_Buffer (Loc,
                   String_Exp  => Make_String_Literal (Loc, "'"),
                   Buffer_Name => New_Copy_Tree (Buffer_Name)));
   end Put_Specific_Type_Name_Qualifier;

   ------------------------------
   -- Put_String_Exp_To_Buffer --
   ------------------------------

   function Put_String_Exp_To_Buffer
     (Loc         : Source_Ptr;
      String_Exp  : Node_Id;
      Buffer_Name : Node_Id;
      Wide_Wide   : Boolean := False) return Node_Id
   is
      Put_Id : constant RE_Id :=
        (if Wide_Wide then RE_Wide_Wide_Put else RE_Put_UTF_8);

      --  We could build a nondispatching call here, but to make
      --  that work we'd have to change Rtsfind spec to make available
      --  corresponding callees out of Ada.Strings.Text_Buffers.Unbounded
      --  (as opposed to from Ada.Strings.Text_Buffers). Seems simpler to
      --  introduce a type conversion and leave it to the optimizer to
      --  eliminate the dispatching. This does not *introduce* any problems
      --  if a no-dispatching-allowed restriction is in effect, since we
      --  are already in the middle of generating a call to T'Class'Image.

      Sink_Exp : constant Node_Id :=
        Make_Type_Conversion (Loc,
          Subtype_Mark =>
            New_Occurrence_Of
              (Class_Wide_Type (RTE (RE_Root_Buffer_Type)), Loc),
          Expression   => Buffer_Name);
   begin
      return
        Make_Procedure_Call_Statement (Loc,
          Name => New_Occurrence_Of (RTE (Put_Id), Loc),
          Parameter_Associations => New_List (Sink_Exp, String_Exp));
   end Put_String_Exp_To_Buffer;

end Exp_Put_Image;
