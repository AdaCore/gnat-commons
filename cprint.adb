------------------------------------------------------------------------------
--                                                                          --
--                         GNAT COMPILER COMPONENTS                         --
--                                                                          --
--                               C P R I N T                                --
--                                                                          --
--                                 B o d y                                  --
--                                                                          --
--          Copyright (C) 1992-2025, Free Software Foundation, Inc.         --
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

with Atree;          use Atree;
with Csets;          use Csets;
with Debug;          use Debug;
with Einfo;          use Einfo;
with Einfo.Entities; use Einfo.Entities;
with Einfo.Utils;    use Einfo.Utils;
with Errout;         use Errout;
with Exp_Util;       use Exp_Util;
with Lib;            use Lib;
with Namet;          use Namet;
with Nlists;         use Nlists;
with Opt;            use Opt;
with Osint;          use Osint;
with Osint.C;        use Osint.C;
with Output;         use Output;
with Restrict;       use Restrict;
with Rident;         use Rident;
with Sem;
with Sem_Aux;        use Sem_Aux;
with Sem_Eval;       use Sem_Eval;
with Sem_Mech;       use Sem_Mech;
with Sem_Util;       use Sem_Util;
with Sinfo;          use Sinfo;
with Sinfo.Nodes;    use Sinfo.Nodes;
with Sinfo.Utils;    use Sinfo.Utils;
with Sinput;         use Sinput;
with Snames;         use Snames;
with Stand;          use Stand;
with Stringt;        use Stringt;
with Table;
with Ttypes;         use Ttypes;
with Types;          use Types;
with Uintp;          use Uintp;
with Urealp;         use Urealp;
with System.HTable;  use System.HTable;
with System.OS_Lib;  use System.OS_Lib;

package body Cprint is

   Anon_Struct_Prefix  : constant String := "_s";
   Anon_Union_Prefix   : constant String := "_u";
   --  Prefix of the internal name given to anonymous unions and structs (since
   --  anonymous unions and structs are not supported by C90).

   Current_Source_File : Source_File_Index;
   --  Index of source file whose generated code is being dumped

   Dump_Node : Node_Id := Empty;
   --  This is set to the current node, used for printing line numbers

   FLCache_N  : Node_Id := Empty;
   FLCache_FL : Physical_Line_Number;
   FLCache_LL : Physical_Line_Number;
   --  Cache for First_Line and Last_Line (N records last node for which any
   --  of these subprograms were called, FL and LL record the corresponding
   --  First and Last physical line numbers for this node).

   Freeze_Level : Int := 0;
   --  Keep track of freeze level (incremented on entry to freeze actions and
   --  decremented on exit). Used to know if we are within freeze actions.

   Indent : Nat := 0;
   --  Number of columns for current line output indentation

   Next_Line_To_Print : Physical_Line_Number := 1;
   --  This keeps track of the next physical line number to process in
   --  Write_Source_Lines.

   No_Physical_Line_Number : constant Physical_Line_Number :=
                               Physical_Line_Number'Last;
   --  Used internally to indicate no line number available

   Unrolling_Full_Type_Decl : Boolean := False;
   --  True if the backend is unrolling a full type declaration.

   --  The following constants are used by Write_Uint. They are initialized as
   --  shown when Source_Dump is called:

   ints  : Nat renames Standard_Integer_Size;
   longs : Nat renames Standard_Long_Integer_Size;
   lls   : Nat renames Standard_Long_Long_Integer_Size;
   --  Length in bits of int, long, long long

   LNegInt  : Uint; --  -(Uint_2 ** (ints - 1));
   LPosInt  : Uint; --  abs (LNegInt + 1);
   LNegLong : Uint; --  -(Uint_2 ** (longs - 1));
   LPosLong : Uint; --  abs (LNegLong + 1);
   LNegLL   : Uint; --  -(Uint_2 ** (lls - 1));
   LPosLL   : Uint; --  abs (LNegLL + 1);
   --  Bounds of int, long, long long

   LPosU    : Uint; --  (Uint_2 ** ints) - 1;
   LNegU    : Uint; --  -LPosU;
   LPosUL   : Uint; --  (Uint_2 ** longs) - 1;
   LNegUL   : Uint; --  -LPosUL;
   LPosULL  : Uint; --  (Uint_2 ** lls) - 1;
   LNegULL  : Uint; --  -LPosULL;
   --  Bounds of unsigned, long unsigned, long long unsigned

   ------------------------------------------
   -- Procedures for printing C constructs --
   ------------------------------------------

   procedure Cprint_Declare
     (Ent        : Entity_Id;
      Add_Access : Boolean := False;
      Semicolon  : Boolean := True);
   --  Wrapper of Cprint_Type_Reference and Cprint_Object_Reference which
   --  provides the following extra functionality:
   --    * Declare each entity just once
   --    * If Semicolon is True then emit the closing semicolon and prepend
   --      indentation if needed.

   function Cprint_Object_Reference
     (Ent        : Entity_Id;
      Add_Access : Boolean := False) return Boolean;
   --  Print a normal C declaration for an object. The output does not include
   --  the terminating semicolon. If Add_Access is set to true, then the object
   --  has an extra access, i.e. if we have A of type B then a declaration for
   --  A of type *B is output. Note that there is no indent call, the caller
   --  should call Indent if a new line is needed.

   function Cprint_Type_Reference
     (Ent        : Entity_Id;
      Add_Access : Boolean := False) return Boolean;
   --  Print a typedef declaration for a type. The output does not include the
   --  terminating semicolon. If Add_Access is set to true, then the type has
   --  an extra access, i.e. if we have A of type B then a declaration for A of
   --  type *B is output. Note that there is no indent call, the caller should
   --  call Indent if a new line is needed.

   procedure Cprint_Difference (Val1 : Node_Id; Val2 : Uint; B : Boolean);
   --  Outputs the value of Val1 - Val2, using a single integer value if the
   --  value is known at compile time and otherwise prints val1 - val2. B
   --  is True if parens should be used in the compound case, false otherwise.
   --  Overflows are ignored.

   procedure Cprint_Difference
     (Val1          : Node_Id;
      Val2          : Node_Id;
      Minus_One_Min : Boolean);
   --  Same as above.
   --  In addition, if Minus_One_Min is True, generate Max (Val2 - Val1, -1)
   --  to ensure that we never generate a value below -1. In other words,
   --  assume that this procedure is called to generate array bounds which
   --  should never be negative (case of 'Last < 'First).
   --  Overflows are ignored.

   procedure Cprint_Node (Node : Node_Id; Declaration : Boolean := False);
   --  Prints a single node. No new lines are output, except as required for
   --  splitting lines that are too long to fit on a single physical line.
   --  No output is generated at all if Node is Empty. No trailing or leading
   --  blank characters are generated.
   --  If Declaration is True then use the symbolic name associated with Node,
   --  otherwise this subprogram is allowed to replace Node by its value in
   --  case of e.g. a constant.

   procedure Cprint_Node_List (List : List_Id; New_Lines : Boolean := False);
   --  Prints the nodes in a list with no separating characters. This is used
   --  in the case of lists of items which are printed on separate lines using
   --  the current indentation amount. New_Lines controls the generation of
   --  New_Line calls. If False, no New_Line calls are generated. If True,
   --  then New_Line calls are generated as needed to ensure that each list
   --  item starts at the beginning of a line.

   procedure Cprint_Node_Paren (N : Node_Id);
   --  Prints node, adding parentheses if N is an operator, or short circuit
   --  operation or other subexpression which needs parenthesizing as an
   --  operand (we always fully parenthesize expression trees in the C output).

   procedure Cprint_Opt_Node_List (List : List_Id);
   --  Like Cprint_Node_List, but prints nothing if List = No_List

   procedure Cprint_Type_Name (Typ : Entity_Id; Use_Typedef : Boolean := True);
   --  Output C representation of Ada type Typ.
   --  If Use_Typedef is True, the Typ name is just printed since it is assumed
   --  to be a typedef name. You can set it to False to avoid this behavior.
   --  This is used when Cprint_Type_Name is called from typedef circuitry, to
   --  avoid a typedef pointing to itself!

   -----------------------
   -- Local Subprograms --
   -----------------------

   procedure Append_Subprogram_Prefix (Spec : Node_Id);
   --  Append "_ada_" to the name if this is a library-level subprogram,
   --  so it can be invoked as a main subprogram from the bind module.

   procedure Check_Attributes (E : Entity_Id);
   --  Check whether we must emit __attribute__ clauses, and emit them if so.

   function Check_Sloc (S : Source_Ptr) return Boolean;
   --  Return False if we are not in the current source file (e.g.
   --  instantiation, inlining).

   procedure Check_Volatile_Atomic (N : Node_Id);
   --  Check if the C volatile specifier is needed to declare N and add it if
   --  so. Also generate a warning when Volatile_Full_Access or Atomic is set.

   procedure Col_Check (N : Nat);
   --  Check that at least N characters remain on current line, and if not,
   --  then start an extra line with two characters extra indentation for
   --  continuing text on the next line.

   procedure Declare_Enumeration_Type (Typ : Entity_Id);
   --  Output the declaration of the enumeration Typ

   procedure Declare_Subprogram_Types (N : Node_Id);
   --  Force the declaration of the types of the subprogram formals
   --  (including the return type of functions).

   procedure Dump_Type (Typ : Entity_Id);
   --  Dump type and indentation if Typ has not been dumped yet and it is
   --  not defined in the Standard package. For private types dump their
   --  full view and only when the names of the full_view and the partial
   --  view differ dump also the partial view.

   function First_Line (N : Node_Id) return Physical_Line_Number;
   --  Given a subtree, determines the first physical line number for any node
   --  in the subtree. Returns No_Physical_Line_Number if no value found.

   function Get_Full_View (Id : Entity_Id) return Entity_Id;
   --  Return the full view of Id, or Id itself

   function Last_Line (N : Node_Id) return Physical_Line_Number;
   --  Given a subtree, determines the last physical line number for any node
   --  in the subtree. Returns No_Physical_Line_Number if no value found.

   procedure Get_First_Last_Line (N : Node_Id);
   --  Determines first and last physical line number for subtree N, placing
   --  the result in FLCache. Result is No_Physical_Line_Number if node N does
   --  not come from current source file.

   function Has_Or_Inherits_Enum_Rep_Clause (E : Entity_Id) return Boolean;
   --  Return True if the enumeration type E or some of its parents has an
   --  enumeration representation clause.

   function In_Instantiation (S : Source_Ptr) return Boolean;
   --  Returns True if the source location corresponds with an instantiation

   function Is_Out_Mode_Access_Formal (E : Node_Id) return Boolean;
   --  Returns True if E is an OUT or IN-OUT access formal

   function Is_Packed_Array (Typ : Entity_Id) return Boolean;
   --  Returns True if Typ is a packed array

   function Is_Simple_Unchecked_Union (Typ : Entity_Id) return Boolean;
   --  Returns True if Typ is an Unchecked_Union record type declaration with
   --  all its components declared in its variant parts.

   function Is_Supported_Variable_Size_Record (Typ : Entity_Id) return Boolean;
   --  Returns True if Typ is a record with discriminants whose last field is
   --  an array which depends on its discriminants.

   function Is_Unsigned_Or_Modular_Type (Typ : Entity_Id) return Boolean;
   pragma Inline (Is_Unsigned_Or_Modular_Type);
   --  Return True if Typ is an unsigned or a modular type

   procedure Indent_Begin;
   --  Increase indentation level

   procedure Indent_End;
   --  Decrease indentation level

   function Last_Field (Typ : Node_Id) return Node_Id;
   --  Return the last field of a given record type

   procedure Output_Anon_Struct_Name (N : Node_Id);
   --  Output the internal name given to the anonymous struct generated for
   --  a variant part of a record type that has several components.

   procedure Output_Packed_Array_Type (Typ : Node_Id);
   --  Output corresponding packed array type if Typ is a packed array

   function Pass_Pointer (Ent : Entity_Id) return Boolean;
   --  Ent is the entity for a formal parameter. This function returns True if
   --  the corresponding object must be passed by using a pointer in C (i.e. by
   --  adding * in the definition of the formal, and & for calls). This is True
   --  for OUT and IN OUT parameters and for by-ref types.
   --  Note that it is never True for arrays, since in C, arrays are always
   --  passed in pointer form in any case.

   procedure Warn (Msg : String; N : Node_Or_Entity_Id);
   --  Wrapper around Error_Msg_N to not emit a message if N comes from a
   --  predefined unit

   procedure Write_C_Char_Code (CC : Char_Code);
   --  Write a given character in a suitable form for the C language.

   procedure Write_Id (N : Node_Id);
   --  N is a node with a Chars field. This procedure writes the name that
   --  will be used in the generated code associated with the name. For a
   --  node with no associated entity, this is simply the Chars field. For
   --  the case where there is an entity associated with the node, we print
   --  the name associated with the entity (since it may have been encoded).
   --  One other special case is that an entity has an active external name
   --  (i.e. an external name present with no address clause), then this
   --  external name is output. This procedure also deals with outputting
   --  declarations of referenced types, if not output earlier.

   procedure Write_Integer_Type
     (Siz : Int; Signed : Boolean; Typ : Entity_Id := Empty);
   --  Output an integer type given the size Siz in bits, rounded to the next
   --  power of two (8, 16, 32, 64). If Signed, reference integer_xx, otherwise
   --  reference unsigned_xx.

   procedure Write_Indent;
   --  Start a new line and write indentation spacing

   procedure Write_Indent_Str (S : String);
   --  Start a new line and write indent spacing followed by given string

   procedure Write_Name_Col_Check (N : Name_Id);
   --  Write name (using Write_Name) with initial column check, and possible
   --  initial Write_Indent (to get new line) if current line is too full.

   procedure Write_Param_Specs (N : Node_Id);
   --  Output parameter specifications for node (which is either a function or
   --  procedure specification with a Parameter_Specifications field)

   procedure Write_Source_Lines
     (From : Physical_Line_Number;
      To   : Physical_Line_Number);
   --  From, To are the start/end physical line numbers for the construct
   --  whose C translation is about to be printed. This routine takes care of
   --  generating required #line directives, and also in Dump_Source_Text mode,
   --  prints non-comment source Ada lines as C comments.

   procedure Write_Source_Lines (N : Node_Id);
   --  Same, but From, To are First_Line, Last_Line of node N

   procedure Write_Str_Col_Check (S : String);
   --  Write string (using Write_Str) with initial column check, and possible
   --  initial Write_Indent (to get new line) if current line is too full.

   procedure Write_Uint
     (U            : Uint;
      Column_Check : Boolean := True;
      Modular      : Boolean := False);
   --  Write Uint.
   --  If Column_Check is True, perform initial column check and possible
   --  initial Write_Indent (to get new line) if current line is too full.
   --  The output is always in decimal. Takes care of special cases of the
   --  largest negative number, and possible long integer output.
   --  If Modular is True, output Uint as an unsigned C integer.

   procedure Write_Ureal_Col_Check (Node : Node_Id);
   --  Write Ureal with column checks and a possible initial Write_Indent (to
   --  get new line) if current line is too full. If the number is too big to
   --  be generated then report an error.

   procedure db (S : String; N : Int);
   pragma Warnings (Off, db);
   --  Debugging output, given string and integer value

   type Header_Num is range 1 .. 4096;

   function Hash (N : Node_Id) return Header_Num;
   --  Simple Hash function for Node_Ids

   package Cprint_Node_Stack is new Table.Table (
     Table_Component_Type => Node_Id,
     Table_Index_Type     => Nat,
     Table_Low_Bound      => 1,
     Table_Initial        => 32,
     Table_Increment      => 100,
     Table_Name           => "Cprint_Node_Stack");
   --  Table of enclosing nodes of the Cprint_Node tree traversal. Used to
   --  identify references to types.

   package Entity_Table is new Simple_HTable
     (Header_Num => Header_Num,
      Element    => Boolean,
      No_Element => False,
      Key        => Node_Id,
      Hash       => Hash,
      Equal      => "=");
   --  Hash table of entities, to record which entity has been dumped already

   procedure Register_Entity (E : Entity_Id);
   --  Register E in Entity_Table

   procedure Write_Itypes_In_Subtree (N : Node_Id);
   --  Write all the itypes defined in the subtree N which have not been
   --  written yet.

   -----------------------------
   -- Write_Itypes_In_Subtree --
   -----------------------------

   procedure Write_Itypes_In_Subtree (N : Node_Id) is
      function Search_Entities (N : Node_Id) return Traverse_Result;
      --  Subtree visitor which invokes Write_Itype with all the found
      --  entities.

      procedure Write_Itype (Typ : Node_Id);
      --  Subsidiary of Search_Entities. If Typ is an Itype that has not
      --  been written yet, write it. If Typ is any other kind of entity
      --  or tree node, the call is ignored.

      ---------------------
      -- Search_Entities --
      ---------------------

      function Search_Entities (N : Node_Id) return Traverse_Result is
         Def_Id : constant Entity_Id := Defining_Entity_Or_Empty (N);
      begin
         if Present (Def_Id) then
            return Search_Entities (Def_Id);
         end if;

         if Nkind (N) in N_Entity then
            Write_Itype (N);
         end if;

         if Nkind (N) in N_Has_Etype then
            Write_Itype (Etype (N));
         end if;

         return OK;
      end Search_Entities;

      -----------------
      -- Write_Itype --
      -----------------

      procedure Write_Itype (Typ : Node_Id) is
      begin
         if No (Typ)
           or else not Is_Itype (Typ)
           or else Entity_Table.Get (Typ)
         then
            return;
         end if;

         --  Skip types depending on discriminants

         if Size_Depends_On_Discriminant (Typ)
           or else (Is_Array_Type (Typ)
                     and then Depends_On_Discriminant (First_Index (Typ)))
         then
            Register_Entity (Typ);
            return;
         end if;

         pragma Assert (Nkind (Typ) in N_Entity);
         Cprint_Declare (Typ);
      end Write_Itype;

      ------------------
      -- Write_Itypes --
      ------------------

      procedure Write_Itypes is new Traverse_Proc (Search_Entities);
      --  Subtree visitor instantiation

   --  Start of processing for Write_Itypes_In_Subtree

   begin
      Write_Itypes (N);
   end Write_Itypes_In_Subtree;

   ----------------------
   -- Check_Attributes --
   ----------------------

   procedure Check_Attributes (E : Entity_Id) is
      procedure Check_Alignment (Ent : Entity_Id);
      --  Check whether an explicit alignment clause is specified, and emit
      --  corresponding C clause if so.

      procedure Check_Linker_Section (Ent : Entity_Id);
      --  Check whether an explicit Linker_Section pragma or aspect is
      --  specified, and emit corresponding C code if so.

      procedure Check_Machine_Attributes (Ent : Entity_Id);
      --  Check whether some explicit Machine_Attribute pragma is specified,
      --  and emit corresponding C code if so.

      function Has_Alignment (E : Entity_Id) return Boolean;
      --  Check whether an explicit alignment clause is specified

      function Has_Linker_Section (E : Entity_Id) return Boolean;
      --  Check whether an explicit Linker_Section pragma or aspect is
      --  specified.

      function Has_Machine_Attributes (E : Entity_Id) return Boolean;
      --  Check whether explicit Machine_Attribute pragmas are specified

      ---------------------
      -- Check_Alignment --
      ---------------------

      procedure Check_Alignment (Ent : Entity_Id) is
      begin
         if Present (Alignment_Clause (Ent)) then
            Write_Indent_Str ("GNAT_ALIGN(");
            Write_Uint (Alignment (Ent));
            Write_Str  (")");
         end if;
      end Check_Alignment;

      --------------------------
      -- Check_Linker_Section --
      --------------------------

      procedure Check_Linker_Section (Ent : Entity_Id) is
         Args : List_Id;
         Sect : Node_Id;

      begin
         --  The front end allows applying pragma/aspect Linker_Section to
         --  types, variables, and subprograms, but the GCC C compiler
         --  restricts the use of attribute 'section' to variables and
         --  subprograms.

         if Present (Linker_Section_Pragma (Ent)) then
            Args := Pragma_Argument_Associations (Linker_Section_Pragma (Ent));
            Sect := Expr_Value_S (Get_Pragma_Arg (Last (Args)));

            if Is_Object (Ent) then
               Write_Char (' ');
            end if;

            Write_Indent_Str ("GNAT_LINKER_SECTION(");
            Write_Str ("""");
            pragma Assert (Nkind (Sect) = N_String_Literal);
            String_To_Name_Buffer (Strval (Sect));
            Write_Str (Name_Buffer (1 .. Name_Len));
            Write_Str ("""");

            Write_Str  (")");
         end if;
      end Check_Linker_Section;

      ------------------------------
      -- Check_Machine_Attributes --
      ------------------------------

      procedure Check_Machine_Attributes (Ent : Entity_Id) is
         Arg1     : Node_Id;
         Arg2     : Node_Id;
         Arg3     : Node_Id;
         Num_Args : Nat;
         Rep_Item : Node_Id;

      begin
         if No (First_Rep_Item (Ent)) then
            return;
         end if;

         Rep_Item := First_Rep_Item (Ent);

         while Present (Rep_Item) loop
            if Nkind (Rep_Item) = N_Pragma
              and then Pragma_Name (Rep_Item) = Name_Machine_Attribute
            then
               Num_Args :=
                 List_Length (Pragma_Argument_Associations (Rep_Item));

               Arg1 := First (Pragma_Argument_Associations (Rep_Item));
               Arg2 := Next (Arg1);

               Write_Indent_Str ("GNAT_ATTRIBUTE(");
               String_To_Name_Buffer (Strval (Expression (Arg2)));
               Write_Str (Name_Buffer (1 .. Name_Len));

               if Num_Args > 2 then
                  Arg3 := Next (Arg2);
                  Write_Char ('(');

                  if Nkind (Expression (Arg3)) = N_Integer_Literal then
                     Write_Int (UI_To_Int (Intval (Expression (Arg3))));

                  elsif Nkind (Expression (Arg3)) = N_String_Literal then
                     String_To_Name_Buffer (Strval (Expression (Arg3)));
                     Write_Str (Name_Buffer (1 .. Name_Len));

                  else
                     Error_Msg_N ("unsupported argument", Rep_Item);
                  end if;

                  Write_Char (')');
               end if;

               if Num_Args > 3 then
                  Error_Msg_N ("unsupported number of arguments", Rep_Item);
               end if;

               Write_Char (')');
            end if;

            Next_Rep_Item (Rep_Item);
         end loop;
      end Check_Machine_Attributes;

      -------------------
      -- Has_Alignment --
      -------------------

      function Has_Alignment (E : Entity_Id) return Boolean is
      begin
         return Present (Alignment_Clause (E));
      end Has_Alignment;

      ------------------------
      -- Has_Linker_Section --
      ------------------------

      function Has_Linker_Section (E : Entity_Id) return Boolean is
      begin
         return Present (Linker_Section_Pragma (E));
      end Has_Linker_Section;

      ----------------------------
      -- Has_Machine_Attributes --
      ----------------------------

      function Has_Machine_Attributes (E : Entity_Id) return Boolean is
         Rep_Item : Node_Id;

      begin
         if Present (First_Rep_Item (E)) then
            Rep_Item := First_Rep_Item (E);

            while Present (Rep_Item) loop
               if Nkind (Rep_Item) = N_Pragma
                 and then Pragma_Name (Rep_Item) = Name_Machine_Attribute
               then
                  return True;
               end if;

               Next_Rep_Item (Rep_Item);
            end loop;
         end if;

         return False;
      end Has_Machine_Attributes;

   begin
      if Is_Subprogram (E) then
         if Has_Linker_Section (E)
           or else Has_Machine_Attributes (E)
         then
            Indent_Begin;
            Check_Linker_Section (E);
            Check_Machine_Attributes (E);
            Indent_End;
            Write_Indent;
         end if;

      elsif Is_Object (E)
        and then Ekind (E) not in Record_Field_Kind
      then
         if Has_Alignment (E)
           or else Has_Linker_Section (E)
           or else Has_Machine_Attributes (E)
         then
            Indent_Begin;
            Check_Alignment (E);
            Check_Linker_Section (E);
            Check_Machine_Attributes (E);
            Indent_End;
         end if;

      --  Types, record components, and discriminants

      else
         if Has_Alignment (E)
           or else Has_Machine_Attributes (E)
         then
            Indent_Begin;
            Check_Alignment (E);
            Check_Machine_Attributes (E);
            Indent_End;
         end if;
      end if;
   end Check_Attributes;

   ----------------
   -- Check_Sloc --
   ----------------

   function Check_Sloc (S : Source_Ptr) return Boolean is
   begin
      return
        not In_Instantiation (S)
          and then Get_Source_File_Index (S) = Current_Source_File;
   end Check_Sloc;

   ---------------------------
   -- Check_Volatile_Atomic --
   ---------------------------

   procedure Check_Volatile_Atomic (N : Node_Id) is
   begin
      if Is_Atomic (N)
        or else Has_Atomic_Components (N)
        or else Is_Volatile_Full_Access (N)
        or else Is_Volatile (N)
        or else Has_Volatile_Components (N)
      then
         Write_Str ("volatile ");
      end if;
   end Check_Volatile_Atomic;

   ---------------
   -- Col_Check --
   ---------------

   procedure Col_Check (N : Nat) is
   begin
      if N + Column > Sprint_Line_Limit then
         Write_Indent_Str ("  ");
      end if;
   end Col_Check;

   --------------------
   -- Cprint_Declare --
   --------------------

   procedure Cprint_Declare
     (Ent        : Entity_Id;
      Add_Access : Boolean := False;
      Semicolon  : Boolean := True)
   is
      Debug          : constant Boolean := False;
      Need_Semicolon : Boolean;
   begin
      --  Only declare each entity once

      if Entity_Table.Get (Ent) then
         if Debug then
            Write_Eol;
            Write_Str ("/* skipped: ");
            Cprint_Node (Ent);
            Write_Str (" */");
            Write_Eol;
         end if;

         return;
      end if;

      Register_Entity (Ent);

      --  No declaration required for itypes associated with procedures

      if Is_Itype (Ent)
        and then Ekind (Ent) = E_Subprogram_Type
        and then Etype (Ent) = Standard_Void_Type
      then
         return;
      end if;

      --  Handle entities that come from the limited view

      if From_Limited_With (Ent)
        and then Present (Non_Limited_View (Ent))
      then
         declare
            NL_View : constant Entity_Id := Non_Limited_View (Ent);
            NL_Typ  : Entity_Id := NL_View;

         begin
            --  Output code if the nonlimited view is available and it is
            --  not still an incomplete type (if at this stage it is still
            --  an incomplete type it means that we have not seen yet its
            --  full declaration, and it is unclear if we can generate any
            --  C code).

            --  We invoke Cprint_Node with the non-incomplete type declaration
            --  to ensure that we properly unroll private types.

            if Is_Class_Wide_Type (NL_View) then
               NL_Typ := Root_Type (NL_View);

               if Ekind (NL_Typ) /= E_Incomplete_Type then
                  Cprint_Node (Parent (NL_Typ));

                  --  And now we output the declaration of this class-wide type
                  --  declaration.

                  Cprint_Declare (NL_View, Add_Access, Semicolon);
               end if;

            else
               if Ekind (NL_Typ) /= E_Incomplete_Type then
                  Cprint_Node (NL_View);
               end if;
            end if;

            return;
         end;
      end if;

      if Semicolon and Last_Char /= ' ' then
         Write_Indent;
      end if;

      if Is_Type (Ent) then
         Need_Semicolon := Cprint_Type_Reference (Ent, Add_Access);
      else
         Need_Semicolon := Cprint_Object_Reference (Ent, Add_Access);
      end if;

      if Semicolon and Need_Semicolon then
         Write_Char (';');
      end if;

      if Is_Private_Type (Ent) then
         Register_Entity (Get_Full_View (Ent));
      end if;
   end Cprint_Declare;

   -----------------------
   -- Cprint_Difference --
   -----------------------

   procedure Cprint_Difference (Val1 : Node_Id; Val2 : Uint; B : Boolean) is
      Modular : constant Boolean := Is_Modular_Integer_Type (Etype (Val1));
   begin
      if Compile_Time_Known_Value (Val1) then
         Write_Uint (Expr_Value (Val1) - Val2, Modular => Modular);

      elsif Val2 = Uint_0 then
         Cprint_Node (Val1);

      elsif B then
         Write_Str_Col_Check ("(");
         Cprint_Node (Val1);
         Write_Str_Col_Check (" - ");
         Write_Uint (Val2, Modular => Modular);
         Write_Str_Col_Check (")");

      else
         Cprint_Node (Val1);
         Write_Str_Col_Check (" - ");
         Write_Uint (Val2, Modular => Modular);
      end if;
   end Cprint_Difference;

   procedure Cprint_Difference
     (Val1          : Node_Id;
      Val2          : Node_Id;
      Minus_One_Min : Boolean)
   is
   begin
      if Compile_Time_Known_Value (Val2) then
         Cprint_Difference (Val1, Expr_Value (Val2), Minus_One_Min);

      elsif Is_Entity_Name (Val1) and then Is_Entity_Name (Val2)
        and then Entity (Val1) = Entity (Val2)
      then
         Write_Str_Col_Check ("0");

      else
         --  When Minus_One_Min is True, then generate safeguard:

         --  (Val1 < Val2 ? -1 : Val1 - Val2)

         --  Note that we rely on the front end to remove side effects by
         --  stabilizing values into temporaries, so we do not need to worry
         --  about side effects here.

         if Minus_One_Min then
            Write_Str_Col_Check ("(");
            Cprint_Node (Val1);
            Write_Str_Col_Check (" < (");
            Cprint_Node (Val2);
            Write_Str_Col_Check (") ? -1 : ");
         end if;

         Cprint_Node (Val1);
         Write_Str_Col_Check (" - ");

         --  Add parens around expression if needed

         if Nkind (Val2) in N_Identifier | N_Expanded_Name then
            Cprint_Node (Val2);
         else
            Write_Str_Col_Check ("(");
            Cprint_Node (Val2);
            Write_Str_Col_Check (")");
         end if;

         if Minus_One_Min then
            Write_Str_Col_Check (")");
         end if;
      end if;
   end Cprint_Difference;

   -----------------
   -- Cprint_Node --
   -----------------

   --  WARNING: This routine handles a stack of nodes. Return statements must
   --  be replaced by gotos which jump to the end of the routine and update the
   --  contents of the stack.

   procedure Cprint_Node (Node : Node_Id; Declaration : Boolean := False) is
      Save_Dump_Node : constant Node_Id := Dump_Node;

      procedure Convert_Float_To_Integer (Expr : Node_Id);
      --  Convert a float value to an integer value applying the same reasoning
      --  described in gcc-interface/trans.c (convert_with_check, handling of
      --  !truncatep).

      ------------------------------
      -- Convert_Float_To_Integer --
      ------------------------------

      procedure Convert_Float_To_Integer (Expr : Node_Id) is
         Point_5_Pred : constant String := "0.49999999999999994";
         --  Represents Long_Float'Pred (0.5)

      begin
         --  The code below is duplicating the expression which can be
         --  arbitrarily complex.

         Write_Char ('(');
         Cprint_Node_Paren (Expr);
         Write_Str (" >= 0.0 ? ");
         Cprint_Node_Paren (Expr);
         Write_Str (" + " & Point_5_Pred & " : ");
         Cprint_Node_Paren (Expr);
         Write_Str (" - " & Point_5_Pred & ")");
      end Convert_Float_To_Integer;

   --  Start of processing for Cprint_Node

   begin
      if Node = Empty then
         return;
      end if;

      --  Setup current dump node

      Cprint_Node_Stack.Append (Node);
      Dump_Node := Node;

      --  Select print circuit based on node kind

      case Nkind (Node) is
         when N_Abort_Statement
            | N_Abortable_Part
            | N_Abstract_Subprogram_Declaration
            | N_Accept_Alternative
            | N_Accept_Statement
         =>
            null;

         when N_Access_Definition =>
            if Present (Access_To_Subprogram_Definition (Node)) then
               Cprint_Node
                 (Access_To_Subprogram_Definition (Node), Declaration => True);
            else
               Write_Str_Col_Check ("* ");
               Cprint_Node (Subtype_Mark (Node), Declaration => True);
            end if;

         when N_Access_To_Object_Definition
            | N_Access_Function_Definition
            | N_Access_Procedure_Definition
         =>
            --  Processed by Cprint_Declare as part of processing the parent
            --  node (N_Full_Type_Declaration) or the itypes associated with
            --  anonymous access-to-subprogram types.

            raise Program_Error;

         when N_Aggregate
            | N_Allocator
            | N_And_Then
            | N_Aspect_Specification
            | N_Assignment_Statement
            | N_Asynchronous_Select
            | N_At_Clause
         =>
            null;

         when N_Attribute_Definition_Clause =>

            --  The only interesting case left after expansion is for Address
            --  clauses. We only deal with 'Address if the object has a Freeze
            --  node.

            if Get_Attribute_Id (Chars (Node)) = Attribute_Address
              and then Present (Freeze_Node (Entity (Name (Node))))
            then
               Write_Source_Lines (Node);
               Write_Indent_Str ("extern void *_");
               Write_Id (Name (Node));
               Write_Str ("_address;");
               Write_Eol;
               Write_Str ("#define ");
               Write_Id (Name (Node));
               Write_Str (" (*(");
               Check_Volatile_Atomic (Entity (Node));
               Cprint_Node (Etype (Entity (Node)), Declaration => True);
               Write_Str ("* const)_");
               Write_Id (Name (Node));
               Write_Str ("_address)");
               Write_Eol;

               --  Remember that this entity is defined

               Register_Entity (Entity (Name (Node)));
            end if;

         when N_Attribute_Reference
            | N_Block_Statement
            | N_Body_Stub
            | N_Call_Marker
            | N_Case_Expression
            | N_Case_Expression_Alternative
            | N_Case_Statement
            | N_Case_Statement_Alternative
         =>
            null;

         when N_Character_Literal =>
            if Column > Sprint_Line_Limit - 2 then
               Write_Indent_Str ("  ");
            end if;

            --  If an Entity is present, it means that this was one of the
            --  literals in a user-defined character type. In that case, return
            --  the Enumeration_Rep of the entity. Otherwise, use the character
            --  code.

            if Present (Entity (Node)) then
               Write_Uint (Enumeration_Rep (Entity (Node)));
            else
               Write_Char (''');
               Write_C_Char_Code (UI_To_CC (Char_Literal_Value (Node)));
               Write_Char (''');
            end if;

         when N_Code_Statement
            | N_Compilation_Unit
            | N_Compilation_Unit_Aux
         =>
            null;

         when N_Component_Association =>
            Cprint_Node (Expression (Node));

         when N_Component_Clause =>
            null;

         when N_Component_Definition =>

            --  Ada 2005 (AI-230): Access definition components

            if Present (Access_Definition (Node)) then
               Cprint_Node (Access_Definition (Node), Declaration => True);
            else
               pragma Assert (Present (Subtype_Indication (Node)));

               --  Ada 2005 (AI-231)

               Cprint_Node (Subtype_Indication (Node), Declaration => True);
            end if;

         when N_Component_Declaration
            | N_Component_List
            | N_Compound_Statement
            | N_Conditional_Entry_Call
            | N_Constrained_Array_Definition
            | N_Contract
            | N_Decimal_Fixed_Point_Definition
         =>
            null;

         when N_Defining_Character_Literal =>

            --  For enumeration literals of enumeration types that have a
            --  representation clause use directly their value.

            if Ekind (Node) = E_Enumeration_Literal
              and then
                Has_Enumeration_Rep_Clause (Get_Full_View (Etype (Node)))
            then
               Write_Uint (Enumeration_Rep (Node));
            else
               Write_Name_Col_Check (Chars (Ultimate_Alias (Node)));
            end if;

         when N_Defining_Identifier =>

            --  For enumeration literals of enumeration types that have a
            --  representation clause use directly their value.

            if Ekind (Node) = E_Enumeration_Literal
              and then Has_Or_Inherits_Enum_Rep_Clause (Etype (Node))
            then
               declare
                  Typ         : Entity_Id := Etype (Node);
                  Enum_Rep    : Uint;
                  LPosByte    : constant Uint := (Uint_2 ** 8) - 1;
                  LPosWord16  : constant Uint := (Uint_2 ** 16) - 1;
                  LPosWord32  : constant Uint := (Uint_2 ** 32) - 1;

               begin
                  --  Handle derived types

                  while Etype (Typ) /= Typ loop
                     Typ := Etype (Typ);
                  end loop;

                  Enum_Rep := Enumeration_Rep (Node);

                  --  If the enumeration value is negative we cannot output
                  --  its value as a negative number because it is not allowed
                  --  by the C compiler for aggregates.

                  if Enum_Rep < 0
                    and then Is_Unsigned_Or_Modular_Type (Typ)
                  then
                     if Esize (Typ) = 8 then
                        Enum_Rep := LPosByte + Enum_Rep + 1;

                     elsif Esize (Typ) = 16 then
                        Enum_Rep := LPosWord16 + Enum_Rep + 1;

                     elsif Esize (Typ) = 32 then
                        Enum_Rep := LPosWord32 + Enum_Rep + 1;
                     end if;
                  end if;

                  Write_Uint (Enum_Rep,
                    Modular => Is_Unsigned_Or_Modular_Type (Typ));
               end;

            --  For private types whose full-view is an itype use their full
            --  view. Required to ensure generating a consistent name when
            --  its partial or private view entity are referenced since the
            --  output of Write_Id depends on their decoration.

            elsif Is_Private_Type (Node)
              and then Is_Itype (Get_Full_View (Node))
            then
               Write_Id (Get_Full_View (Node));
            else
               Write_Id (Node);
            end if;

         when N_Defining_Operator_Symbol =>
            Write_Name_Col_Check (Chars (Node));

         when N_Defining_Program_Unit_Name =>
            Cprint_Node (Defining_Identifier (Node));

         when N_Delay_Alternative
            | N_Delay_Relative_Statement
            | N_Delay_Until_Statement
            | N_Delta_Constraint
            | N_Derived_Type_Definition
            | N_Designator
            | N_Digits_Constraint
            | N_Discriminant_Association
            | N_Discriminant_Specification
            | N_Elsif_Part
            | N_Empty
            | N_Entry_Body
            | N_Entry_Body_Formal_Part
            | N_Entry_Call_Alternative
            | N_Entry_Call_Statement
            | N_Entry_Declaration
            | N_Entry_Index_Specification
            | N_Enumeration_Representation_Clause
            | N_Enumeration_Type_Definition
            | N_Error
            | N_Exception_Handler
         =>
            null;

         when N_Exception_Declaration
            | N_Exception_Renaming_Declaration
         =>
            Write_Source_Lines (Node);
            Write_Indent;
            Write_Str ("extern void* ");
            Cprint_Node (Defining_Identifier (Node));
            Write_Char (';');

            --  Remember that this entity is defined

            Register_Entity (Defining_Identifier (Node));

         when N_Loop_Flow_Statement =>
            null;

         when N_Expanded_Name =>

            --  At this stage, all names should have been expanded, so any
            --  remaining expanded names can be handled via their Entity.

            Cprint_Node (Entity (Node), Declaration);

         when N_Explicit_Dereference
            | N_Expression_With_Actions
         =>
            null;

         when N_Expression_Function =>
            Write_Indent;
            Cprint_Node (Specification (Node), Declaration => True);

         when N_Delta_Aggregate
            | N_Extended_Return_Statement
            | N_Extension_Aggregate
            | N_Floating_Point_Definition
            | N_Formal_Decimal_Fixed_Point_Definition
            | N_Formal_Derived_Type_Definition
            | N_Formal_Abstract_Subprogram_Declaration
            | N_Formal_Concrete_Subprogram_Declaration
            | N_Formal_Discrete_Type_Definition
            | N_Formal_Floating_Point_Definition
            | N_Formal_Modular_Type_Definition
            | N_Formal_Object_Declaration
            | N_Formal_Ordinary_Fixed_Point_Definition
            | N_Formal_Package_Declaration
            | N_Formal_Private_Type_Definition
            | N_Formal_Incomplete_Type_Definition
            | N_Formal_Signed_Integer_Type_Definition
            | N_Formal_Type_Declaration
            | N_Free_Statement
         =>
            null;

         when N_Freeze_Entity =>
            Freeze_Level := Freeze_Level + 1;
            Cprint_Node_List (Actions (Node));
            Freeze_Level := Freeze_Level - 1;

         when N_Freeze_Generic_Entity =>
            null;

         when N_Full_Type_Declaration =>
            Write_Source_Lines (Node);
            Write_Itypes_In_Subtree (Node);

            declare
               procedure Check_Components
                 (Clist            : Node_Id;
                  Allow_Last_Field : Boolean);
               --  Check validity of components in Clist. Emit an error if a
               --  type whose size depends on a discriminant is found, unless
               --  Allow_Last_Field is True and this is the type of the last
               --  field in a record.

               ----------------------
               -- Check_Components --
               ----------------------

               procedure Check_Components
                 (Clist            : Node_Id;
                  Allow_Last_Field : Boolean)
               is
                  Comp  : Node_Id;
                  Comp2 : Node_Id;
                  Disc  : Node_Id;
                  Discs : List_Id;

               begin
                  --  No action needed if no components are available

                  if No (Clist) then
                     return;
                  end if;

                  Comp := First (Component_Items (Clist));
                  Comp_Loop : while Present (Comp) loop
                     if Nkind (Comp) = N_Component_Declaration then

                        --  Check type of component

                        if Size_Depends_On_Discriminant
                             (Get_Full_View
                               (Etype (Defining_Identifier (Comp))))
                        then
                           if Allow_Last_Field then
                              Discs := Discriminant_Specifications (Node);

                              Disc := First (Discs);
                              while Present (Disc) loop
                                 if Present (Expression (Disc)) then
                                    Warn
                                      ("unsupported type: discriminant " &
                                       "with default value", Disc);
                                    exit;
                                 end if;

                                 Next (Disc);
                              end loop;

                              Comp2 := Comp;

                              loop
                                 Next (Comp2);

                                 exit when No (Comp2);

                                 if Nkind (Comp2) = N_Component_Declaration
                                 then
                                    Warn
                                      ("unsupported type: only the last field "
                                       & "may depend on a discriminant", Comp);
                                    exit Comp_Loop;
                                 end if;
                              end loop;
                           else
                              Warn
                                ("unsupported type: field in variant part " &
                                 "cannot depend on a discriminant", Comp);
                           end if;

                           exit Comp_Loop;
                        end if;
                     end if;

                     Next (Comp);
                  end loop Comp_Loop;

                  if Present (Variant_Part (Clist)) then
                     Comp := First (Variants (Variant_Part (Clist)));

                     while Present (Comp) loop
                        Check_Components
                          (Component_List (Comp), Allow_Last_Field => False);
                        Next (Comp);
                     end loop;
                  end if;
               end Check_Components;

               --  Local variables

               Typ : constant Entity_Id := Defining_Identifier (Node);

            begin
               --  If this is a first subtype, and base type is not the same as
               --  the first subtype, output a typedef for that as well.

               if Is_First_Subtype (Typ) and then Base_Type (Typ) /= Typ then
                  Cprint_Declare (Base_Type (Typ));
               end if;

               if Has_Discriminants (Typ) then
                  declare
                     Type_Def : Node_Id := Type_Definition (Node);

                  begin
                     if Nkind (Type_Def) = N_Derived_Type_Definition then
                        Type_Def := Record_Extension_Part (Type_Def);
                     end if;

                     --  Check that this is a supported type, for now:
                     --  only the last field may depend on a discriminant (with
                     --  no default value), so that we can map this type to a C
                     --  type:
                     --     typedef struct _<name> {
                     --       field1;
                     --       ...
                     --       <type> last_field[1];
                     --     } <name>;

                     Check_Components
                       (Component_List (Type_Def), Allow_Last_Field => True);
                  end;
               end if;

               --  Now the typedef for the type itself

               Cprint_Declare (Typ);

               if Is_Packed_Array (Typ) then
                  Cprint_Declare (Packed_Array_Impl_Type (Typ));
               end if;
            end;

         when N_Function_Call
            | N_Function_Instantiation
         =>
            null;

         when N_Function_Specification =>
            declare
               Designator : constant Entity_Id :=
                              Unique_Defining_Entity (Node);
               Typ        : constant Entity_Id := Etype (Designator);

            begin
               Append_Subprogram_Prefix (Node);
               Declare_Subprogram_Types (Node);

               if not Is_Public (Designator) then
                  Write_Str_Col_Check ("static ");

                  if Is_Inlined (Designator)
                    or else Has_Pragma_Inline (Designator)
                  then
                     Write_Str_Col_Check ("GNAT_INLINE ");
                  end if;

               elsif Declaration then
                  Write_Str_Col_Check ("extern ");
               end if;

               if Is_Array_Type (Typ) then
                  Warn
                    ("function returning arrays not supported",
                     Result_Definition (Node));
                  Write_Str ("void *");

               else
                  Cprint_Type_Name (Typ);
                  Write_Char (' ');
               end if;
            end;

            Check_Attributes (Defining_Entity (Node));
            Cprint_Node (Defining_Unit_Name (Node), Declaration => True);
            Write_Param_Specs (Node);

            --  Remember that this entity is defined

            Register_Entity (Defining_Entity (Node));

         when N_Generic_Association
            | N_Generic_Function_Renaming_Declaration
            | N_Generic_Package_Declaration
            | N_Generic_Package_Renaming_Declaration
            | N_Generic_Procedure_Renaming_Declaration
            | N_Generic_Subprogram_Declaration
            | N_Goto_Statement
            | N_Goto_When_Statement
            | N_Handled_Sequence_Of_Statements
         =>
            null;

         when N_Identifier =>

            --  If reference to parameter passed by pointer, add deference

            if Is_Formal (Entity (Node))
              and then Pass_Pointer (Entity (Node))
            then
               Write_Str ("(*");
               Write_Id (Node);
               Write_Char (')');

            else
               Write_Id (Node);
            end if;

         when N_If_Expression
            | N_If_Statement
            | N_Implicit_Label_Declaration
            | N_In
            | N_Incomplete_Type_Declaration
            | N_Index_Or_Discriminant_Constraint
            | N_Indexed_Component
         =>
            null;

         when N_Integer_Literal =>

            --  Note: do not bother with writing in hex in C output for now

            --  Protect the backend against not fully decorated nodes; for
            --  example, the alignment value may have no Etype.

            if Present (Etype (Node)) then
               Write_Uint
                 (U       => Intval (Node),
                  Modular => Is_Modular_Integer_Type (Etype (Node)));
            else
               Write_Uint (Intval (Node));
            end if;

         when N_Iterated_Component_Association
            | N_Iterated_Element_Association
            | N_Iteration_Scheme
            | N_Iterator_Specification
         =>
            null;

         when N_Itype_Reference =>
            Cprint_Declare (Itype (Node));

         when N_Label =>
            Write_Source_Lines (Node);
            Write_Indent;
            Write_Id (Identifier (Node));
            Write_Str (": ;");

         when N_Loop_Parameter_Specification
            | N_Loop_Statement
            | N_Mod_Clause
            | N_Modular_Type_Definition
            | N_Not_In
            | N_Null
            | N_Null_Statement
            | N_Number_Declaration
         =>
            null;

         when N_Object_Declaration =>
            declare
               procedure Output_Specifiers
                 (Id        : Entity_Id;
                  Is_Extern : Boolean := False);
               --  Output the storage class specifier followed by the type
               --  qualifier specifier associated with Id.

               -----------------------
               -- Output_Specifiers --
               -----------------------

               procedure Output_Specifiers
                 (Id        : Entity_Id;
                  Is_Extern : Boolean := False)
               is
                  Typ : constant Entity_Id := Get_Full_View (Etype (Id));
               begin
                  --  Generate packaged array integer type before specifiers

                  Output_Packed_Array_Type (Typ);

                  --  C storage specifier: 'extern' in this context

                  if Is_Extern then
                     Write_Indent_Str ("extern ");
                  end if;

                  --  C type-qualifiers are 'const', 'restrict', or 'volatile'

                  --  Handle 'const'

                  if Constant_Present (Node) then
                     declare
                        Expr : Node_Id;

                     begin
                        if Present (Full_View (Id)) then
                           Expr := Expression (Parent (Full_View (Id)));
                        else
                           Expr := Expression (Node);
                        end if;

                        if Present (Expr)
                          and then not No_Initialization (Node)
                        then
                           Write_Str ("const ");
                        end if;
                     end;
                  end if;

                  --  'volatile' is handled by Cprint_Object_Reference
               end Output_Specifiers;

               --  Local variables

               Id  : constant Entity_Id := Defining_Identifier (Node);
               Typ : constant Entity_Id := Get_Full_View (Etype (Id));

            begin
               Write_Itypes_In_Subtree (Node);

               --  Nothing to do if this is a debug renaming type or the object
               --  has already been processed, or there is an address clause on
               --  the object (will be handled as part of
               --  N_Attribute_Definition_Clause)

               if Typ = Standard_Debug_Renaming_Type
                 or else Entity_Table.Get (Id)
                 or else Present (Address_Clause (Id))
               then
                  null;

               --  Normal case

               else
                  Write_Source_Lines (Node);
                  Write_Indent;

                  Output_Specifiers (Id, Is_Extern => True);
                  Cprint_Declare (Id, Semicolon => False);

                  if Last_Char /= ASCII.NUL then
                     Write_Char (';');
                  end if;

                  Register_Entity (Id);

                  --  Ensure that we do not generate object declarations twice
                  --  in case of public/private views.

                  if Constant_Present (Node)
                    and then Present (Full_View (Id))
                  then
                     Register_Entity (Full_View (Id));
                  end if;
               end if;
            end;

         when N_Object_Renaming_Declaration
            | N_Op_Abs
            | N_Op_Add
            | N_Op_And
            | N_Op_Concat
            | N_Op_Divide
            | N_Op_Eq
            | N_Op_Expon
            | N_Op_Ge
            | N_Op_Gt
            | N_Op_Le
            | N_Op_Lt
            | N_Op_Minus
            | N_Op_Mod
            | N_Op_Multiply
            | N_Op_Ne
            | N_Op_Not
            | N_Op_Or
            | N_Op_Plus
            | N_Op_Rem
            | N_Op_Rotate_Left
            | N_Op_Rotate_Right
            | N_Op_Shift_Right
            | N_Op_Shift_Right_Arithmetic
            | N_Op_Shift_Left
            | N_Op_Subtract
            | N_Op_Xor
            | N_Operator_Symbol
            | N_Ordinary_Fixed_Point_Definition
            | N_Or_Else
            | N_Others_Choice
            | N_Package_Body
         =>
            null;

         when N_Package_Declaration =>
            Write_Indent;
            Cprint_Node (Specification (Node), Declaration => True);

         when N_Package_Instantiation
            | N_Package_Renaming_Declaration
         =>
            null;

         when N_Package_Specification =>
            Write_Source_Lines (Node);
            Cprint_Node_List (Visible_Declarations (Node));

            if Present (Private_Declarations (Node)) then
               Cprint_Node_List (Private_Declarations (Node));
            end if;

         when N_Parameter_Association =>
            null;

         when N_Parameter_Specification =>
            declare
               Ent    : constant Entity_Id := Defining_Identifier (Node);
               Typ    : constant Entity_Id := Get_Full_View (Etype (Ent));
               Ignore : Boolean;

            begin
               if (Is_Record_Type (Typ)
                    or else Is_Array_Type (Typ)
                    or else Is_Descendant_Of_Address (Typ))
                 and then Ekind (Ent) = E_In_Parameter
                 and then not Is_Uplevel_Referenced_Entity (Ent)
               then
                  Write_Str ("const ");
               end if;

               Ignore :=
                 Cprint_Object_Reference
                   (Ent, Add_Access => Pass_Pointer (Ent));
            end;

         when N_Pop_Constraint_Error_Label
            | N_Pop_Program_Error_Label
            | N_Pop_Storage_Error_Label
         =>
            null;

         when N_Private_Extension_Declaration
            | N_Private_Type_Declaration
         =>
            --  We cannot delay declaration in C in general, and since we
            --  do not care about privacy in the generated code, go ahead
            --  and generate the type here.

            declare
               Prev_State : constant Boolean := Unrolling_Full_Type_Decl;
            begin
               Unrolling_Full_Type_Decl := True;
               Cprint_Declare (Full_View (Defining_Identifier (Node)));
               Unrolling_Full_Type_Decl := Prev_State;
            end;

         when N_Push_Constraint_Error_Label
            | N_Push_Program_Error_Label
            | N_Push_Storage_Error_Label
            | N_Pragma
            | N_Pragma_Argument_Association
            | N_Procedure_Call_Statement
            | N_Procedure_Instantiation
         =>
            null;

         when N_Procedure_Specification =>
            declare
               Subp : constant Entity_Id := Unique_Defining_Entity (Node);
            begin
               Append_Subprogram_Prefix (Node);
               Write_Source_Lines (Node);
               Declare_Subprogram_Types (Node);

               if not Is_Public (Subp) then
                  Write_Str_Col_Check ("static ");

                  if Is_Inlined (Subp) or else Has_Pragma_Inline (Subp) then
                     Write_Str_Col_Check ("GNAT_INLINE ");
                  end if;

               elsif Declaration then
                  Write_Str_Col_Check ("extern ");
               end if;

               Write_Str_Col_Check ("void ");
               Check_Attributes (Defining_Entity (Node));
               Cprint_Node (Defining_Unit_Name (Node), Declaration => True);
               Write_Param_Specs (Node);

               --  Remember that this entity is defined

               Register_Entity (Defining_Entity (Node));
            end;

         when N_Protected_Body
            | N_Protected_Definition
            | N_Protected_Type_Declaration
            | N_Qualified_Expression
            | N_Quantified_Expression
            | N_Raise_Expression
            | N_Raise_xxx_Error
            | N_Raise_Statement
            | N_Raise_When_Statement
            | N_Range
            | N_Range_Constraint
         =>
            null;

         when N_Real_Literal =>
            if Ekind (Etype (Node)) in Fixed_Point_Kind then
               Write_Uint (Corresponding_Integer_Value (Node));
            else
               Write_Ureal_Col_Check (Node);
            end if;

         when N_Real_Range_Specification
            | N_Record_Definition
            | N_Record_Representation_Clause
         =>
            null;

         when N_Reference
            | N_Requeue_Statement
            | N_SCIL_Dispatch_Table_Tag_Init
            | N_SCIL_Dispatching_Call
            | N_SCIL_Membership_Test
            | N_Return_When_Statement
            | N_Simple_Return_Statement
            | N_Selected_Component
            | N_Selective_Accept
            | N_Signed_Integer_Type_Definition
            | N_Single_Protected_Declaration
            | N_Single_Task_Declaration
            | N_Slice
            | N_Interpolated_String_Literal
         =>
            null;

         when N_String_Literal =>
            declare
               Str : constant String_Id := Strval (Node);
            begin
               --  This test for line overflow is not quite right because of
               --  the business of escaping back slashes, but it's near enough.

               if String_Length (Str) + Column > Sprint_Line_Limit then
                  Write_Indent_Str ("  ");
               end if;

               --  Output string literal

               Write_Char ('"');

               for J in 1 .. String_Length (Str) loop
                  Write_C_Char_Code (Get_String_Char (Str, J));
               end loop;

               Write_Char ('"');
            end;

         when N_Subprogram_Body =>
            null;

         when N_Subprogram_Declaration =>
            declare
               Subp : constant Entity_Id := Unique_Defining_Entity (Node);

            begin
               Write_Indent;
               Write_Itypes_In_Subtree (Specification (Node));

               --  Do not print intrinsic subprograms

               if Convention (Subp) = Convention_Intrinsic
                 or else Is_Intrinsic_Subprogram (Subp)
               then
                  null;

               --  Do not print C imported subprograms if -gnatd.5

               elsif Debug_Flag_Dot_5
                 and then Is_Imported (Subp)
                 and then Convention (Subp) = Convention_C
               then
                  null;

               --  Do not print front-end-inlined subprograms

               elsif Has_Pragma_Inline_Always (Subp) then
                  null;

               else
                  if Last_Char = ';' then
                     Write_Indent;
                  end if;

                  Cprint_Node (Specification (Node), Declaration => True);
                  Write_Char (';');
               end if;
            end;

         when N_Subprogram_Renaming_Declaration =>
            null; -- not output in C code

         when N_Subtype_Declaration =>
            Write_Source_Lines (Node);
            Cprint_Declare (Defining_Identifier (Node));

         when N_Subtype_Indication
            | N_Subunit
            | N_Target_Name
            | N_Task_Body
            | N_Task_Definition
            | N_Task_Type_Declaration
            | N_Terminate_Alternative
            | N_Timed_Entry_Call
            | N_Triggering_Alternative
            | N_Type_Conversion
         =>
            null;

         when N_Unchecked_Type_Conversion =>
            declare
               function Is_Pointer_Type (Typ : Entity_Id) return Boolean;
               --  Return True if Typ is an access type or descendant of
               --  System.Address.

               ---------------------
               -- Is_Pointer_Type --
               ---------------------

               function Is_Pointer_Type (Typ : Entity_Id) return Boolean is
               begin
                  return Is_Access_Type (Typ)
                    or else Is_Descendant_Of_Address (Typ);
               end Is_Pointer_Type;

               --  Local variables

               Target_Typ    : constant Entity_Id :=
                                 Get_Full_View (Entity (Subtype_Mark (Node)));
               Parens_Needed : Natural := 0;
               Source        : Node_Id;
               Source_Typ    : Entity_Id;

               Source_Already_Output : Boolean := False;

            begin
               --  In the case of nested unchecked type conversions we generate
               --  code that directly performs the cast of the innermost source
               --  type to the outermost target type. In this way the generated
               --  code is simpler and cleaner (the semantic analyzer has
               --  previously checked that they all match!).

               Source := Expression (Node);
               while Nkind (Source) = N_Unchecked_Type_Conversion loop
                  Source := Expression (Source);
               end loop;

               Source_Typ := Get_Full_View (Etype (Source));

               if Is_Packed_Array (Source_Typ) then
                  Source_Typ := Packed_Array_Impl_Type (Source_Typ);
               end if;

               --  No need to generate a cast if both types match. Compare base
               --  types, since in the generated C code all derived types and
               --  subtypes are equivalent.

               if Base_Type (Source_Typ) = Base_Type (Target_Typ) then
                  null;

               --  Ignore array type conversions which are not supported in C,
               --  and assume this conversion is not needed.

               elsif Ekind (Target_Typ) = E_Array_Subtype then
                  null;

               elsif

                 --  discrete-or-fixed-point <-> discrete-or-fixed-point

                 (Is_Discrete_Or_Fixed_Point_Type (Source_Typ)
                   and then Is_Discrete_Or_Fixed_Point_Type (Target_Typ))

                 --  access/address <-> access/address

                 or else (Is_Pointer_Type (Source_Typ)
                           and then Is_Pointer_Type (Target_Typ))
               then
                  Write_Str ("((");
                  Cprint_Type_Name (Target_Typ);
                  Write_Str (")(");
                  Parens_Needed := 2;

               elsif Is_Composite_Type (Source_Typ)
                 or else Is_Composite_Type (Target_Typ)
                 or else Ekind (Source_Typ) /= Ekind (Target_Typ)
               then
                  --  Strip extra type conversion

                  Source := Unqual_Conv (Source);

                  if (Is_Entity_Name (Source)
                        and then Is_Object (Entity (Source)))
                    or else
                      (Nkind (Source) = N_Selected_Component
                         and then Is_Entity_Name (Selector_Name (Source))
                         and then Is_Object (Entity (Selector_Name (Source))))
                  then
                     Write_Str ("(*(");
                     Cprint_Type_Name (Target_Typ);
                     Write_Str ("*)(&");
                     Parens_Needed := 2;

                  elsif Is_Real_Type (Etype (Source))
                    and then
                      (Is_Fixed_Point_Type (Target_Typ)
                        or else Is_Integer_Type (Target_Typ))
                  then
                     Write_Str ("((");
                     Cprint_Type_Name (Target_Typ);
                     Write_Str (")(");
                     Parens_Needed := 2;

                     Convert_Float_To_Integer (Source);
                     Source_Already_Output := True;

                  elsif Nkind (Source) = N_Explicit_Dereference then
                     Write_Str ("(*(");
                     Cprint_Type_Name (Target_Typ);
                     Write_Str ("*)(");
                     Parens_Needed := 2;

                  --  If source is not an object, should do a copy to a
                  --  temporary. For now emit an error.

                  else
                     Error_Msg_N ("unsupported unchecked_conversion", Node);
                  end if;
               else
                  Error_Msg_N ("unsupported unchecked_conversion", Node);
               end if;

               if not Source_Already_Output then
                  Cprint_Node_Paren (Source);
               end if;

               for J in 1 .. Parens_Needed loop
                  Write_Char (')');
               end loop;
            end;

         when N_Unconstrained_Array_Definition
            | N_Unused_At_Start
            | N_Unused_At_End
            | N_Use_Package_Clause
            | N_Use_Type_Clause
            | N_Validate_Unchecked_Conversion
            | N_Variant
            | N_Variant_Part
            | N_Variable_Reference_Marker
            | N_With_Clause
            | N_External_Initializer
         =>
            null;
      end case;

      Cprint_Node_Stack.Decrement_Last;
      Dump_Node := Save_Dump_Node;
   end Cprint_Node;

   ----------------------
   -- Cprint_Node_List --
   ----------------------

   procedure Cprint_Node_List (List : List_Id; New_Lines : Boolean := False) is
      Node : Node_Id;

   begin
      if Is_Non_Empty_List (List) then
         Node := First (List);

         loop
            Cprint_Node (Node);
            Next (Node);
            exit when Node = Empty;
         end loop;
      end if;

      if New_Lines and then Column /= 1 then
         Write_Eol;
      end if;
   end Cprint_Node_List;

   -----------------------
   -- Cprint_Node_Paren --
   -----------------------

   procedure Cprint_Node_Paren (N : Node_Id) is
   begin
      --  Add parens if we have an operator or short circuit operation. But
      --  don't add the parens if already parenthesized, since we will get
      --  them anyway and don't add if definitely not needed.

      if Nkind (N) in N_Op
          or else Nkind (N) in N_And_Then
                             | N_Attribute_Reference
                             | N_Explicit_Dereference
                             | N_If_Expression
                             | N_In
                             | N_Not_In
                             | N_Or_Else
      then
         Write_Char ('(');
         Cprint_Node (N);
         Write_Char (')');
      else
         Cprint_Node (N);
      end if;
   end Cprint_Node_Paren;

   --------------------------
   -- Cprint_Opt_Node_List --
   --------------------------

   procedure Cprint_Opt_Node_List (List : List_Id) is
   begin
      if Present (List) then
         Cprint_Node_List (List);
      end if;
   end Cprint_Opt_Node_List;

   -----------------------------
   -- Cprint_Object_Reference --
   -----------------------------

   function Cprint_Object_Reference
     (Ent        : Entity_Id;
      Add_Access : Boolean := False) return Boolean
   is
      Original_Type : Entity_Id := Etype (Ent);
      Typ           : Entity_Id := Get_Full_View (Original_Type);

      procedure Add_Star;
      --  Outputs '*' if Add_Access is True, otherwise does nothing

      procedure Declare_Array_Formal;
      --  Declare the array formal Ent

      procedure Declare_Object;
      --  Declare the variable associated with Ent

      procedure Declare_Variable_Size_Object;
      --  Declare object Ent whose last field depends on its discriminant
      --  constraints.

      --------------
      -- Add_Star --
      --------------

      procedure Add_Star is
      begin
         if Add_Access then
            Write_Char ('*');
         end if;
      end Add_Star;

      --------------------------
      -- Declare_Array_Formal --
      --------------------------

      procedure Declare_Array_Formal is
         Orig_Full_Type : constant Entity_Id := Get_Full_View (Original_Type);
      begin
         if Is_Access_Type (Typ) then
            if Is_Out_Mode_Access_Formal (Ent) then
               Cprint_Node (Orig_Full_Type, Declaration => True);
               Write_Str ("* ");
            else
               declare
                  DDT : constant Entity_Id :=
                          Get_Full_View (Designated_Type (Orig_Full_Type));

               begin
                  if Is_Array_Type (DDT) and then Is_Constrained (DDT) then
                     Write_Id (DDT);
                     Write_Char (' ');
                  else
                     Write_Id (Orig_Full_Type);
                     Write_Char (' ');
                     Add_Star;
                  end if;
               end;
            end if;
         else
            Cprint_Node (Orig_Full_Type, Declaration => True);
            Write_Char (' ');
         end if;

         Cprint_Node (Ent, Declaration => True);
      end Declare_Array_Formal;

      --------------------
      -- Declare_Object --
      --------------------

      procedure Declare_Object is
      begin
         Cprint_Node (Original_Type, Declaration => True);

         Write_Char (' ');
         Add_Star;
         Cprint_Node (Ent, Declaration => True);

         Check_Attributes (Ent);
      end Declare_Object;

      ----------------------------------
      -- Declare_Variable_Size_Object --
      ----------------------------------

      procedure Declare_Variable_Size_Object is
      begin
         --  For an object declaration whose type is a record with
         --  discriminants and whose last field depends on this
         --  discriminant, generate:
         --    unsigned_8 _<id>[<size>];
         --    #define <id> (*(<type>)_<id>)

         Write_Str ("unsigned_8 _");
         Cprint_Node (Ent, Declaration => True);
         Write_Str ("[]");

         --  Set attributes: given that this is an internal declaration, when
         --  no alignment is explicitly given to the entity we must propagate
         --  the alignment of its type declaration.

         if No (Alignment_Clause (Ent)) then
            Write_Indent_Str ("GNAT_ALIGN(GNAT_ALIGNOF(");
            Cprint_Node (Typ, Declaration => True);
            Write_Str ("))");
         end if;

         Check_Attributes (Ent);
         Write_Str (";");

         Write_Eol;
         Write_Str ("#define ");
         Cprint_Node (Ent, Declaration => True);
         Write_Str (" (*(");
         Cprint_Node (Original_Type, Declaration => True);
         Write_Str (" *)_");
         Cprint_Node (Ent, Declaration => True);
         Write_Str (")");
         Write_Eol;

         --  Remember that this entity is defined

         Register_Entity (Ent);
      end Declare_Variable_Size_Object;

   --  Start of processing for Cprint_Object_Reference

   begin
      if Is_Packed_Array (Typ) then
         Output_Packed_Array_Type (Typ);
         Typ := Packed_Array_Impl_Type (Typ);
         Original_Type := Typ;
      end if;

      Check_Volatile_Atomic (Ent);

      if Ekind (Ent) = E_Variable
        and then Is_Supported_Variable_Size_Record (Typ)
      then
         Declare_Variable_Size_Object;
         return False;

      elsif Is_Formal (Ent)
        and then
          (Is_Array_Type (Typ)
            or else
              (Is_Access_Type (Typ)
                and then
                  Is_Array_Type (Get_Full_View (Designated_Type (Typ)))))
      then
         Declare_Array_Formal;
         return True;

      --  Common case

      else
         Declare_Object;
         return True;
      end if;
   end Cprint_Object_Reference;

   ---------------------------
   -- Cprint_Type_Reference --
   ---------------------------

   function Cprint_Type_Reference
     (Ent        : Entity_Id;
      Add_Access : Boolean := False) return Boolean
   is
      Original_Type  : constant Entity_Id := Etype (Ent);
      Typ            : constant Entity_Id := Get_Full_View (Original_Type);
      Need_Semicolon : Boolean := True;

      procedure Add_Star;
      --  Outputs '*' if Add_Access is True, otherwise does nothing

      procedure Check_Unsupported_Types;
      --  Report an error on type declarations that have unsupported features

      procedure Declare_Access_Type (Typ : Entity_Id);
      --  Output the declaration of the discrete type Typ

      procedure Declare_Access_To_Array_Type (Typ : Entity_Id);
      --  Output the declaration of the access-to-array type Typ

      procedure Declare_Array_Type (Typ : Entity_Id);
      --  Output the declaration of the array type Typ

      procedure Declare_Dependent_Types (Typ : Entity_Id);
      --  Declare types on which Typ depends. Required to handle private types
      --  since we generate the code of its full view when we see the partial
      --  view.

      procedure Declare_Discrete_Type (Typ : Entity_Id);
      --  Output the declaration of the discrete type Typ

      procedure Declare_Fixed_Point_Type (Typ : Entity_Id);
      --  Output the declaration of the fixed-point type Typ

      procedure Declare_Record_Type (Typ : Entity_Id);
      --  Output the declaration of the record type Typ

      procedure Declare_Subtype (Typ : Entity_Id);
      --  Output the declaration of Ent as a subtype of Typ

      procedure Fix_Indent;
      --  Fix the output indentation (depending on the last character of the
      --  previous output).

      --------------
      -- Add_Star --
      --------------

      procedure Add_Star is
      begin
         if Add_Access then
            Write_Char ('*');
         end if;
      end Add_Star;

      -----------------------------
      -- Check_Unsupported_Types --
      -----------------------------

      procedure Check_Unsupported_Types is
      begin
         if (Is_Record_Type (Ent) or else Is_Array_Type (Ent))
           and then Reverse_Storage_Order (Ent)
         then
            Error_Msg_N ("non default storage order not supported", Ent);
         end if;
      end Check_Unsupported_Types;

      ----------------------------------
      -- Declare_Access_To_Array_Type --
      ----------------------------------

      procedure Declare_Access_To_Array_Type (Typ : Entity_Id) is
      begin
         if not Is_Constrained (Get_Full_View (Designated_Type (Typ))) then
            Warn ("unconstrained array not supported", Typ);
         end if;

         Cprint_Type_Name (Designated_Type (Typ));
         Write_Char (' ');

         --  No need to define a pointer to the array if this access
         --  type is an itype associated with a formal; otherwise we
         --  erroneously would generate the typedef of a pointer to a
         --  pointer.

         if Is_Itype (Ent)
           and then Nkind (Associated_Node_For_Itype (Ent)) in
                      N_Function_Specification | N_Procedure_Specification
         then
            null;
         else
            Write_Char ('*');
         end if;

         Cprint_Node (Ent, Declaration => True);
      end Declare_Access_To_Array_Type;

      -------------------------
      -- Declare_Access_Type --
      -------------------------

      procedure Declare_Access_Type (Typ : Entity_Id) is
         procedure Write_Access_To_Subprogram_Decl;
         --  Generate the C profile associated with an access-to-subprogram
         --  declaration.

         -------------------------------------
         -- Write_Access_To_Subprogram_Decl --
         -------------------------------------

         procedure Write_Access_To_Subprogram_Decl is
            DT : constant Node_Id := Designated_Type (Typ);

         begin
            if Etype (DT) = Standard_Void_Type then
               Write_Str ("void ");
            else
               Write_Name_Col_Check (Chars (Etype (DT)));
               Write_Str (" ");
            end if;

            Write_Str_Col_Check ("(*");
            Write_Id (Typ);
            Write_Str_Col_Check (")");

            Write_Param_Specs (DT);
         end Write_Access_To_Subprogram_Decl;

      --  Start of processing for Declare_Access_Type

      begin
         Write_Str ("typedef ");
         Check_Volatile_Atomic (Typ);

         if Ekind (Ent) in E_Access_Protected_Subprogram_Type
                         | E_Access_Subprogram_Type
                         | E_Anonymous_Access_Subprogram_Type
         then
            Write_Access_To_Subprogram_Decl;

         elsif Is_Array_Type (Get_Full_View (Designated_Type (Typ))) then
            Declare_Access_To_Array_Type (Typ);

         else
            declare
               DDT : Entity_Id := Get_Full_View (Designated_Type (Typ));

            begin
               if Is_Record_Type (DDT) then
                  Write_Str ("struct _");
               end if;

               if Ekind (DDT) = E_Record_Subtype then
                  DDT := Etype (DDT);
               end if;

               --  Although for class-wide types we generated a typedef
               --  renaming the C type associated with its root type we
               --  must reference here the Root_Type; otherwise the C
               --  compiler reports that we are referencing an incomplete
               --  type.

               if Is_Class_Wide_Type (DDT) then
                  Cprint_Type_Name (Root_Type (DDT));
               else
                  Cprint_Type_Name (DDT);
               end if;
            end;

            --  For access-to-subprogram references there is no need to
            --  generate an explicit dereference, since we generate a
            --  typedef which has it (see Write_Access_To_Subprogram_Decl).

            if Ekind (Typ) = E_Anonymous_Access_Subprogram_Type then
               Write_Str (" ");
            else
               Write_Str (" *");
               Add_Star;
            end if;

            Cprint_Node (Ent, Declaration => True);
         end if;

         Check_Attributes (Ent);
      end Declare_Access_Type;

      ------------------------
      -- Declare_Array_Type --
      ------------------------

      procedure Declare_Array_Type (Typ : Entity_Id) is
         Idx : Nat := 0;
         --  Position of the current array index

         procedure Declare_Pointer_To_Component_Type;
         --  Output declaration of pointer to component type

         procedure Output_Known_Length (Indx : Node_Id);
         --  If the array length exceeds the maximum C array length then
         --  generate code that computes it; otherwise compute the array
         --  length at compile time.

         function Is_Unidimensional_Array_Type (E : Entity_Id) return Boolean;
         --  Return True if E is an array with 1 dimension

         ---------------------------------------
         -- Declare_Pointer_To_Component_Type --
         ---------------------------------------

         procedure Declare_Pointer_To_Component_Type is
         begin
            Write_Str ("typedef ");
            Check_Volatile_Atomic (Typ);
            Cprint_Type_Name (Component_Type (Typ));
            Write_Char (' ');

            if not Is_Constrained (Typ) then
               Write_Char ('*');
            end if;

            Cprint_Node (Ent, Declaration => True);
         end Declare_Pointer_To_Component_Type;

         ----------------------------------
         -- Is_Unidimensional_Array_Type --
         ----------------------------------

         function Is_Unidimensional_Array_Type
           (E : Entity_Id) return Boolean
         is
            Full_E : constant Entity_Id := Get_Full_View (E);
         begin
            return
              Is_Array_Type (Full_E)
                and then (No (First_Index (Full_E))
                           or else No (Next_Index (First_Index (Full_E))));
         end Is_Unidimensional_Array_Type;

         -------------------------
         -- Output_Known_Length --
         -------------------------

         procedure Output_Known_Length (Indx : Node_Id) is
            LBD      : constant Node_Id := Type_Low_Bound (Etype (Indx));
            UBD      : constant Node_Id := Type_High_Bound (Etype (Indx));
            Length   : Uint;

         begin
            Length := Expr_Value (UBD) - Expr_Value (LBD) + Uint_1;

            if Length < Uint_0 then
               Length := Uint_0;
            elsif Length > LPosInt then
               Length := LPosInt;
            end if;

            Write_Uint (Length);
         end Output_Known_Length;

         --  Local variables

         Indx : Node_Id;
         LBD  : Node_Id;
         UBD  : Node_Id;

      --  Start of processing for Declare_Array_Type

      begin
         if not Is_Constrained (Typ) then
            if not Is_Unidimensional_Array_Type (Typ) then
               Warn ("unconstrained array not supported", Typ);
            end if;

            Declare_Pointer_To_Component_Type;

         --  Handle constrained array types

         else
            Declare_Pointer_To_Component_Type;

            --  Loop through subscripts

            Idx  := 1;
            Indx := First_Index (Typ);
            loop
               Write_Char ('[');
               LBD := Type_Low_Bound (Etype (Indx));
               UBD := Type_High_Bound (Etype (Indx));

               if Compile_Time_Known_Value (LBD)
                 and then Compile_Time_Known_Value (UBD)
               then
                  Output_Known_Length (Indx);
               end if;

               Write_Char (']');

               Idx := Idx + 1;
               Next_Index (Indx);
               exit when No (Indx);
            end loop;
         end if;

         Check_Attributes (Ent);
      end Declare_Array_Type;

      -----------------------------
      -- Declare_Dependent_Types --
      -----------------------------

      procedure Declare_Dependent_Types (Typ : Entity_Id) is
         procedure Declare_Access_Dependent_Types;
         --  Force the declaration of the designated type of access type Typ

         procedure Declare_Array_Dependent_Types;
         --  Force the declaration of the component type of the array type Typ

         procedure Declare_Record_Dependent_Types;
         --  Force the declaration of the types of the discriminants and
         --  components of the record type Typ.

         ------------------------------------
         -- Declare_Access_Dependent_Types --
         ------------------------------------

         procedure Declare_Access_Dependent_Types is
         begin
            --  For access types ensure that its designated type is declared.
            --  Access-to-procedure types are obviously excluded;
            --  access-to-record types are excluded since Cprint_Type_Reference
            --  has support for access-to-incomplete record types. For example:

            --        type Rec;
            --        type Ptr is access all Rec;
            --        type Rec is record
            --           Next : Ptr;
            --        end record;

            if Etype (Designated_Type (Typ)) /= Standard_Void_Type
              and then not
                Is_Record_Type (Get_Full_View (Designated_Type (Typ)))
            then
               Dump_Type (Designated_Type (Typ));
            end if;

            --  Ensure that the designated type of access-to-constrained-array
            --  types is defined.

            if Ekind (Ent) = E_Access_Subtype
              and then Is_Array_Type (Get_Full_View (Designated_Type (Ent)))
              and then Is_Constrained (Get_Full_View (Designated_Type (Ent)))
            then
               Dump_Type (Designated_Type (Ent));
            end if;
         end Declare_Access_Dependent_Types;

         -----------------------------------
         -- Declare_Array_Dependent_Types --
         -----------------------------------

         procedure Declare_Array_Dependent_Types is
         begin
            Dump_Type (Component_Type (Typ));
         end Declare_Array_Dependent_Types;

         ------------------------------------
         -- Declare_Record_Dependent_Types --
         ------------------------------------

         procedure Declare_Record_Dependent_Types is
            procedure Declare_Component_Types (Clist : Node_Id);
            --  Recursive routine to declare the type of each list component

            procedure Declare_Discriminant_Types (Typ : Node_Id);
            --  Declare the type of each discriminant of Typ

            -----------------------------
            -- Declare_Component_Types --
            -----------------------------

            procedure Declare_Component_Types (Clist : Node_Id) is
               Comp : Node_Id;
               Typ  : Entity_Id;
               Var  : Node_Id;

            begin
               --  No action needed if no components are available

               if No (Clist) then
                  return;
               end if;

               Comp := First (Component_Items (Clist));
               while Present (Comp) loop

                  --  Skip the declaration of component types defined in
                  --  Standard

                  if Nkind (Comp) = N_Component_Declaration
                    and then Sloc (Etype (Defining_Identifier (Comp))) >
                               Standard_Location
                  then
                     Typ := Etype (Defining_Identifier (Comp));

                     --  Skip types depending on discriminants

                     if Size_Depends_On_Discriminant (Typ) then
                        Register_Entity (Typ);
                     else
                        Dump_Type (Typ);
                     end if;

                     if Is_Packed_Array (Typ) then
                        Dump_Type (Packed_Array_Impl_Type (Typ));
                     end if;
                  end if;

                  Next (Comp);
               end loop;

               --  Handle variant part

               if Present (Variant_Part (Clist)) then
                  Var := First (Variants (Variant_Part (Clist)));

                  while Present (Var) loop
                     Declare_Component_Types (Component_List (Var));
                     Next (Var);
                  end loop;
               end if;
            end Declare_Component_Types;

            --------------------------------
            -- Declare_Discriminant_Types --
            --------------------------------

            procedure Declare_Discriminant_Types (Typ : Node_Id) is
               Discr : Entity_Id;

            begin
               Discr := First_Discriminant (Typ);

               while Present (Discr) loop
                  Dump_Type (Etype (Discr));
                  Next_Discriminant (Discr);
               end loop;
            end Declare_Discriminant_Types;

            --  Local variables

            Decl : Node_Id := Declaration_Node (Typ);
            RecD : Node_Id;

         --  Start of processing for Declare_Record_Dependent_Types

         begin
            if Nkind (Decl) = N_Private_Type_Declaration then
               Decl :=
                 Declaration_Node (Get_Full_View (Defining_Identifier (Decl)));
            end if;

            if Nkind (Decl) = N_Full_Type_Declaration then
               if Has_Discriminants (Typ) then
                  Declare_Discriminant_Types (Typ);
               end if;

               RecD := Type_Definition (Decl);

               if Nkind (RecD) = N_Derived_Type_Definition then
                  RecD := Record_Extension_Part (RecD);
               end if;

               if Nkind (RecD) = N_Record_Definition then
                  Declare_Component_Types (Component_List (RecD));
               end if;
            else
               declare
                  S : constant String := Node_Kind'Image (Nkind (Decl));
               begin
                  Error_Msg_Strlen := S'Length;
                  Error_Msg_String (1 .. Error_Msg_Strlen) := S;
                  Error_Msg_N ("unsupported type (~)", Decl);
               end;

               Write_Str ("/* unsupported type */");
            end if;
         end Declare_Record_Dependent_Types;

      --  Start of processing for Declare_Dependent_Types

      begin
         --  For record types ensure that the types of all the components are
         --  declared before we generate the corresponding C struct.

         if Is_Record_Type (Typ) then
            if Ekind (Typ) not in E_Record_Subtype |
                                  E_Record_Subtype_With_Private
            then
               Declare_Record_Dependent_Types;
            end if;

         --  For array types ensure that its component type is declared

         elsif Is_Array_Type (Typ) then
            Declare_Array_Dependent_Types;

         elsif Is_Access_Type (Typ) then
            Declare_Access_Dependent_Types;
         end if;
      end Declare_Dependent_Types;

      ---------------------------
      -- Declare_Discrete_Type --
      ---------------------------

      procedure Declare_Discrete_Type (Typ : Entity_Id) is
      begin
         Write_Str ("typedef ");
         Check_Volatile_Atomic (Typ);
         Cprint_Type_Name (Typ, Use_Typedef => Typ /= Ent);
         Write_Char (' ');
         Add_Star;
         Cprint_Node (Ent, Declaration => True);
         Check_Attributes (Ent);

         if Is_Enumeration_Type (Typ)
           and then Sloc (Typ) > Standard_Location
         then
            Write_Char (';');
            Write_Indent;
            Declare_Enumeration_Type (Typ);
         end if;
      end Declare_Discrete_Type;

      ------------------------------
      -- Declare_Fixed_Point_Type --
      ------------------------------

      procedure Declare_Fixed_Point_Type (Typ : Entity_Id) is
      begin
         Write_Str ("typedef ");
         Check_Volatile_Atomic (Typ);

         if Etype (Typ) = Typ then

            --  The front end generates unsigned types for fixed-point type
            --  derivations whose range is positive; however, given that
            --  we declare them using their base type, we always generate
            --  signed integer types.

            pragma Assert (not Is_Unsigned_Type (Typ));

            Write_Integer_Type
              (UI_To_Int (Esize (Typ)), Signed => not Is_Unsigned_Type (Typ));
         else
            Cprint_Node (Typ, Declaration => True);
         end if;

         Write_Char (' ');
         Add_Star;
         Cprint_Node (Ent, Declaration => True);
         Check_Attributes (Ent);
      end Declare_Fixed_Point_Type;

      -------------------------
      -- Declare_Record_Type --
      -------------------------

      procedure Declare_Record_Type (Typ : Entity_Id) is
         procedure Declare_Class_Wide_Type;
         --  Output the declaration of the class-wide record type Typ

         procedure Output_Components;
         --  Output record components

         -----------------------------
         -- Declare_Class_Wide_Type --
         -----------------------------

         procedure Declare_Class_Wide_Type is
         begin
            if Ekind (Ent) /= E_Class_Wide_Subtype then
               Write_Str ("typedef struct _");
               Cprint_Node (Root_Type (Ent));
               Write_Str (" _");
               Cprint_Node (Ent, Declaration => True);
               Write_Char (';');
               Write_Indent;
            end if;

            Write_Str ("typedef ");
            Cprint_Node (Root_Type (Ent), Declaration => True);
            Write_Char (' ');
            Cprint_Node (Ent, Declaration => True);
         end Declare_Class_Wide_Type;

         -----------------------
         -- Output_Components --
         -----------------------

         procedure Output_Components is
            Decl           : constant Node_Id := Declaration_Node (Typ);
            Has_Rep_Clause : constant Boolean := Has_Non_Standard_Rep (Typ);
            Comp_Clauses   : List_Id := No_List;
            RecD           : Node_Id;
            Rep_Item       : Node_Id;
            Ignore_Rep     : Boolean;
            Pad_Num        : Int;

            procedure Output_Component_List (Clist : Node_Id);
            --  Recursive routine to output a component list

            procedure Write_Padding (Padding : Uint; Rep_Clause : Node_Id);
            --  Write padding field of Padding size (in bits). Generate an
            --  error message and set Ignore_Rep to True if not possible.

            ---------------------------
            -- Output_Component_List --
            ---------------------------

            procedure Output_Component_List (Clist : Node_Id) is
               Comp       : Node_Id;
               Comp_Size  : Uint;
               Comp_Typ   : Entity_Id;
               FB         : Uint;
               LB         : Uint;
               Pos        : Uint;
               Prev_Bit   : Uint    := Uint_Minus_1;
               Prev_Pos   : Uint    := Uint_0;
               Rep_Clause : Node_Id := Empty;
               Siz        : Uint;
               Var        : Node_Id;

               Bitfield_Warned : Boolean := False;
               Ignore_Comp_Rep : Boolean := False;

               procedure Unsupported_Rep_clause (Comp : Node_Id);
               --  Emit a warning about unsupported representation clause
               --  and ignore further rep clauses.

               ----------------------------
               -- Unsupported_Rep_clause --
               ----------------------------

               procedure Unsupported_Rep_clause (Comp : Node_Id) is
               begin
                  Cprint_Declare (Defining_Identifier (Comp));
                  Warn
                    ("unsupported representation clause, ignored",
                     Rep_Clause);
                  Ignore_Rep := True;

                  --  Reset Has_Non_Standard_Rep since we are ignoring it

                  Set_Has_Non_Standard_Rep
                    (Get_Full_View (Etype (Ent)), False);
               end Unsupported_Rep_clause;

            --  Start of processing for Output_Component_List

            begin
               --  No action needed if no components are available

               if No (Clist) then
                  return;
               end if;

               if Comp_Clauses /= No_List then
                  Rep_Clause := First (Comp_Clauses);
               end if;

               Ignore_Rep := False;
               Pad_Num    := 1;

               --  Output components (ignore types, pragmas etc)

               Comp := First (Component_Items (Clist));

               --  Look for relevant component clause if any

               if Present (Comp)
                 and then Present (Rep_Clause)
                 and then Entity (Component_Name (Rep_Clause)) /=
                            Defining_Identifier (Comp)
               then
                  Warn
                    ("unsupported representation clause (out of order)",
                     Rep_Clause);
                  Ignore_Rep := True;
               end if;

               while Present (Comp) loop
                  if Nkind (Comp) = N_Component_Declaration then
                     Comp_Typ :=
                       Get_Full_View (Etype (Defining_Identifier (Comp)));

                     if Present (Rep_Clause) and then not Ignore_Rep then

                        --  Check that the rep clause has no holes since we
                        --  only support this configuration for now. Also
                        --  check that components are not larger than 64 bits.

                        FB  := Intval (First_Bit (Rep_Clause));
                        LB  := Intval (Last_Bit (Rep_Clause));
                        Pos := Intval (Position (Rep_Clause));

                        if LB < Uint_64 then

                           --  Is padding needed before this field?

                           if not ((FB = Uint_0
                                    and then Pos =
                                      Prev_Pos + (Prev_Bit + Uint_1) / Uint_8)
                                   or else (FB = Prev_Bit + Uint_1
                                            and then Pos = Prev_Pos))
                           then
                              Write_Padding
                                ((Pos - Prev_Pos) * 8 + FB - Prev_Bit - 1,
                                 Rep_Clause);
                              Prev_Bit := LB;
                              Prev_Pos := Pos;
                           end if;

                           --  Use type as-is if it is compatible with C
                           --  bitfields (integer types).

                           Siz := LB - FB + Uint_1;
                           Comp_Size := Esize (Comp_Typ);

                           --  First check whether we have a confirming rep
                           --  clause.

                           if (Present (Comp_Size) and then Siz = Comp_Size)
                             or else
                             (Is_Record_Type (Comp_Typ)
                                and then Has_Record_Rep_Clause (Comp_Typ))
                           then
                              Write_Indent;
                              Cprint_Declare
                                (Defining_Identifier (Comp),
                                 Semicolon => True);
                              Ignore_Comp_Rep := True;

                           --  Replace type by an integer of the right size
                           --  (32 or 64 bits) when possible.

                           elsif Is_Discrete_Type (Comp_Typ) then
                              Write_Indent;

                              if Comp_Size <= Uint_32 then
                                 Write_Integer_Type (32,
                                   Signed => not Is_Unsigned_Type (Comp_Typ));
                              else
                                 Write_Integer_Type (64,
                                   Signed => not Is_Unsigned_Type (Comp_Typ));
                              end if;

                              Write_Char (' ');
                              Cprint_Node
                                (Defining_Identifier (Comp),
                                 Declaration => True);

                           else
                              Unsupported_Rep_clause (Comp);
                           end if;

                           --  Handle some cases of padding, when the size of
                           --  the component type is known by the front end.

                           if Present (Comp_Size) and then Comp_Size < Siz then
                              Siz := Siz - Comp_Size;

                              if Siz > Uint_64 then
                                 Warn
                                   ("unsupported representation clause "
                                    & "(size exceeds 64 bits)",
                                    Rep_Clause);
                                 Ignore_Rep := True;
                                 Set_Has_Non_Standard_Rep
                                   (Get_Full_View (Etype (Ent)), False);

                              else
                                 Write_Str (" : ");
                                 Write_Uint (Comp_Size);
                                 Write_Char (';');
                                 Write_Indent;

                                 if Siz <= Uint_32 then
                                    Write_Integer_Type (32, Signed => False);
                                 else
                                    Write_Integer_Type (64, Signed => False);
                                 end if;

                                 Write_Str (" _pad");
                                 Write_Int (Pad_Num);
                                 Pad_Num := Pad_Num + 1;
                              end if;
                           end if;

                           Prev_Bit := LB;
                           Prev_Pos := Pos;

                           if Ignore_Comp_Rep then
                              Ignore_Comp_Rep := False;
                           elsif not Ignore_Rep then
                              if not Bitfield_Warned then
                                 Error_Msg_N
                                   ("??representation clause mapped to " &
                                    "bitfield", Rep_Clause);
                                 Bitfield_Warned := True;
                              end if;

                              Write_Str (" : ");
                              Write_Uint (Siz);
                              Write_Char (';');
                           end if;
                        else
                           --  Skip error for runtime files

                           if not In_Predefined_Unit (Rep_Clause) then
                              Warn
                                ("unsupported representation clause, ignored",
                                 Rep_Clause);
                              Ignore_Rep := True;
                              Set_Has_Non_Standard_Rep
                                (Get_Full_View (Etype (Ent)), False);
                           end if;

                           Cprint_Declare (Defining_Identifier (Comp));
                        end if;

                        Next (Rep_Clause);

                     else
                        if Size_Depends_On_Discriminant (Comp_Typ) then
                           Write_Indent;
                           Cprint_Node (Component_Type (Base_Type (Comp_Typ)));
                           Write_Char (' ');
                           Cprint_Node (Defining_Identifier (Comp));
                           Write_Str ("[1];");

                        else
                           Cprint_Declare (Defining_Identifier (Comp));
                        end if;
                     end if;
                  end if;

                  Next (Comp);
               end loop;

               --  Output variant part if present

               if Present (Variant_Part (Clist)) then

                  if not Is_Simple_Unchecked_Union (Typ) then
                     Write_Indent_Str ("union {");
                     Indent_Begin;
                  end if;

                  Var := First (Variants (Variant_Part (Clist)));
                  while Present (Var) loop
                     declare
                        VCList  : constant Node_Id := Component_List (Var);
                        VCItems : constant List_Id := Component_Items (VCList);

                     begin
                        --  No output when there are no components in this
                        --  component list. For example, this case corresponds
                        --  with a variant specifying 'when others => null;'.

                        if Is_Empty_List (VCItems) then
                           null;

                        --  If only one component in this component list, we
                        --  can output it as a single member of the union.

                        elsif List_Length (VCItems) = 1 then
                           Output_Component_List (VCList);

                        --  Otherwise we have more than one component, so we
                        --  have to introduce a named struct.

                        else
                           Write_Indent_Str ("struct {");
                           Indent_Begin;
                           Output_Component_List (VCList);
                           Indent_End;
                           Write_Indent_Str ("} ");
                           Output_Anon_Struct_Name (Var);
                           Write_Char (';');
                        end if;
                     end;

                     Next (Var);
                  end loop;

                  --  Generate named unions and structs since anonymous unions
                  --  and structs are not supported by C90

                  if not Is_Simple_Unchecked_Union (Typ) then
                     Indent_End;
                     Write_Indent_Str ("} ");
                     Write_Str (Anon_Union_Prefix);
                     Write_Char (';');
                  end if;
               end if;

               --  Add padding to fill the specified record size if needed

               if Bitfield_Warned
                 and then not Ignore_Rep
                 and then Known_Static_RM_Size (Declare_Record_Type.Typ)
               then
                  Siz :=
                    RM_Size (Declare_Record_Type.Typ) -
                      (Prev_Pos * 8 + Prev_Bit + 1);

                  if Siz > 0 then
                     Write_Padding (Siz, Declare_Record_Type.Typ);
                  end if;
               end if;
            end Output_Component_List;

            -------------------
            -- Write_Padding --
            -------------------

            procedure Write_Padding (Padding : Uint; Rep_Clause : Node_Id) is

               procedure Write_Padding_Variable (Padding : Uint);
               --  Write a padding variable of size padding

               procedure Write_Padding_Variable (Padding : Uint) is
               begin
                  Write_Indent;

                  if Padding <= Uint_32 then
                     Write_Integer_Type (32, Signed => False);
                  else
                     Write_Integer_Type (64, Signed => False);
                  end if;

                  Write_Str (" _pad");
                  Write_Int (Pad_Num);
                  Pad_Num := Pad_Num + 1;
                  Write_Str (" : ");
                  Write_Uint (Padding);
                  Write_Char (';');
               end Write_Padding_Variable;

            begin
               if Padding < Uint_0 then
                  Warn
                    ("unsupported representation clause (unordered bits)",
                     Rep_Clause);
                  Ignore_Rep := True;

               elsif Padding > Uint_64 then
                  declare
                     Padd : Uint := Padding;
                  begin
                     loop
                        Write_Padding_Variable (Uint_64);
                        Padd := Padd - Uint_64;
                        exit when Padd < Uint_64;
                     end loop;

                     if Padd /= 0 then
                        Write_Padding_Variable (Padd);
                     end if;
                  end;
               else
                  Write_Padding_Variable (Padding);
               end if;
            end Write_Padding;

         --  Start of output for Output_Components

         begin
            --  For now, limit cases we handle

            if Nkind (Decl) = N_Full_Type_Declaration then
               RecD := Type_Definition (Decl);

               if Nkind (RecD) = N_Derived_Type_Definition then
                  RecD := Record_Extension_Part (RecD);
               end if;

               if Nkind (RecD) = N_Record_Definition then
                  if Has_Rep_Clause then
                     Rep_Item := First_Rep_Item (Typ);

                     while Present (Rep_Item)
                       and then Nkind (Rep_Item) /=
                                  N_Record_Representation_Clause
                     loop
                        Next_Rep_Item (Rep_Item);
                     end loop;

                     if Present (Rep_Item) then
                        Comp_Clauses := Component_Clauses (Rep_Item);

                        if Present (Variant_Part (Component_List (RecD))) then
                           Error_Msg_N
                             ("unsupported representation clause with variant "
                              & "part", Rep_Item);
                           return;
                        end if;
                     end if;
                  end if;

                  --  Output discriminants (and skip them for Unchecked_Union)

                  declare
                     Disc : Node_Id;
                  begin
                     if Present (Discriminant_Specifications (Decl))
                       and then not Is_Unchecked_Union (Typ)
                     then
                        Disc := First (Discriminant_Specifications (Decl));

                        while Present (Disc) loop
                           Cprint_Declare (Defining_Identifier (Disc));
                           Next (Disc);
                        end loop;
                     end if;
                  end;

                  --  Empty structs are not permitted in C99 (6.2.5:20,
                  --  "A structure type describes a sequentially allocated
                  --  nonempty set of member objects."). We mirror here
                  --  the C++ behavior, where empty structs have size 1.

                  if No (Discriminant_Specifications (Decl))
                    and then No (Component_List (RecD))
                  then
                     Write_Indent_Str ("character _null_record;");

                  --  Output components

                  else
                     Output_Component_List (Component_List (RecD));
                  end if;
               else
                  declare
                     S : constant String := Node_Kind'Image (Nkind (Decl));
                  begin
                     Error_Msg_Strlen := S'Length;
                     Error_Msg_String (1 .. Error_Msg_Strlen) := S;
                     Error_Msg_N ("unsupported type (~)", Decl);
                  end;

                  Error_Msg_N ("unsupported type", Decl);
                  Write_Str ("/* unsupported type */");
               end if;
            else
               declare
                  S : constant String := Node_Kind'Image (Nkind (Decl));
               begin
                  Error_Msg_Strlen := S'Length;
                  Error_Msg_String (1 .. Error_Msg_Strlen) := S;
                  Error_Msg_N ("unsupported type (~)", Decl);
               end;

               Error_Msg_N ("unsupported type", Decl);
               Write_Str ("/* unsupported type */");
            end if;
         end Output_Components;

      --  Start of processing for Declare_Record_Type

      begin
         if Is_Class_Wide_Type (Typ) then
            Declare_Class_Wide_Type;
            return;
         end if;

         Write_Str ("typedef ");
         Check_Volatile_Atomic (Typ);

         if Is_Simple_Unchecked_Union (Typ) then
            Write_Str ("union ");
         else
            Write_Str ("struct ");
         end if;

         Write_Char ('_');
         Cprint_Node (Ent, Declaration => False);
         Write_Str (" {");
         Indent_Begin;

         Output_Components;

         Indent_End;
         Write_Indent_Str ("} ");
         Add_Star;

         --  Add GNAT_PACKED to indicate to the C compiler that it must use the
         --  minimum required memory to represent the type (since bit-field
         --  components are declared using 32- or 64-bit unsigned types).

         if Has_Record_Rep_Clause (Typ) or else Is_Packed (Typ) then
            Write_Str ("GNAT_PACKED ");
         end if;

         Cprint_Node (Ent, Declaration => True);
         Check_Attributes (Ent);
      end Declare_Record_Type;

      ---------------------
      -- Declare_Subtype --
      ---------------------

      procedure Declare_Subtype (Typ : Entity_Id) is
      begin
         Write_Str ("typedef ");
         Check_Volatile_Atomic (Typ);

         --  Handle the declaration of access subtypes whose designated type is
         --  a constrained array type. This is specially needed if the access
         --  type is a subtype of an access-to-unconstrained-array type, since
         --  no fat pointer will be used with this access subtype (the bounds
         --  of the array type are available in the constrained designated
         --  type).

         if Ekind (Ent) = E_Access_Subtype
           and then Is_Array_Type (Get_Full_View (Designated_Type (Ent)))
           and then Is_Constrained (Get_Full_View (Designated_Type (Ent)))
         then
            Declare_Access_To_Array_Type (Ent);
            return;
         end if;

         --  When declaring a scalar typedef, check whether the base type and
         --  the subtype have the same size, otherwise use a different base
         --  type.

         if Is_Scalar_Type (Typ)
           and then Known_Esize (Ent)
           and then Esize (Typ) /= Esize (Ent)
         then
            Write_Integer_Type
              (UI_To_Int (Esize (Ent)),
               Signed => not Is_Unsigned_Or_Modular_Type (Ent));

         elsif Ekind (Ent) = E_String_Literal_Subtype then
            Write_Str ("character");

         elsif Ekind (Ent) = E_Private_Subtype then
            Cprint_Node (Typ, Declaration => True);

            --  Ensure that we do not generate dummy typedef declarations
            --  like: "typedef sometype sometype;"

            pragma Assert (Chars (Typ) /= Chars (Ent));

         else
            Cprint_Node (Original_Type, Declaration => True);

            --  Ensure that we do not generate dummy typedef declarations
            --  like: "typedef sometype sometype;"

            pragma Assert (Chars (Original_Type) /= Chars (Ent));
         end if;

         Write_Char (' ');
         Add_Star;
         Cprint_Node (Ent, Declaration => True);

         if Ekind (Ent) = E_String_Literal_Subtype then
            declare
               Val : Uint := String_Literal_Length (Ent);
            begin
               Write_Str ("[");

               if Val < Uint_0 then
                  Val := Uint_0;
               end if;

               Write_Uint (Val);
               Write_Char (']');
            end;
         end if;

         Check_Attributes (Ent);
      end Declare_Subtype;

      ----------------
      -- Fix_Indent --
      ----------------

      procedure Fix_Indent is
      begin
         if Last_Char = ';' or else Last_Char = '{' then
            Write_Indent;
         end if;
      end Fix_Indent;

   --  Start of processing for Cprint_Type_Reference

   begin
      Check_Unsupported_Types;

      --  Ensure the declaration of Typ and its dependent types. Required for
      --  private types since we generate the code of its full view when we see
      --  the partial view.

      if Ekind (Ent) = E_Record_Type then
         Declare_Dependent_Types (Ent);
      end if;

      Declare_Dependent_Types (Typ);
      Fix_Indent;

      if not Entity_Table.Get (Typ)
        and then (Entity_Is_In_Main_Unit (Typ) or else Is_Itype (Typ))
      then
         Cprint_Declare (Typ);
         Write_Indent;
      end if;

      --  Untagged private types and all subtypes (including untagged record
      --  subtypes). Array subtypes are excluded since their lengths most
      --  probably differ.

      if Typ /= Ent
        and then Ekind (Ent) /= E_Array_Subtype
        and then not Is_Tagged_Type (Ent)
      then

         --  Force the declaration of its parent type if we are unrolling a
         --  private type since we may be traversing subtype declarations
         --  bottom-up. Skip entities defined in Standard.

         if Unrolling_Full_Type_Decl
           and then Sloc (Typ) > Standard_Location
         then
            Cprint_Declare (Typ);

            if Last_Char = ';' then
               Write_Indent;
            end if;
         end if;

         Declare_Subtype (Typ);

      --  Discrete type

      elsif Is_Discrete_Type (Typ) then
         Declare_Discrete_Type (Typ);

      --  Access type

      elsif Is_Access_Type (Typ) then
         Declare_Access_Type (Typ);

      --  Record type

      elsif Is_Record_Type (Typ) then
         if Ekind (Ent) in E_Record_Subtype | E_Record_Subtype_With_Private
         then
            Declare_Subtype (Ent);
         else
            pragma Assert
              (Is_Class_Wide_Type (Ent) or else Ekind (Ent) = E_Record_Type);
            Declare_Record_Type (Ent);
         end if;

      --  Array type

      elsif Is_Array_Type (Typ) then
         --  For array subtypes, directly use this entity to compute the
         --  length of the array.

         if Ekind (Ent) = E_Array_Subtype then
            Declare_Array_Type (Ent);
         else
            Declare_Array_Type (Typ);
         end if;

      elsif Is_Fixed_Point_Type (Typ) then
         Declare_Fixed_Point_Type (Typ);

      --  For anything else, other than a type declaration, assume we have
      --  typedef reference.

      elsif Typ /= Ent then
         Write_Str ("typedef ");
         Check_Volatile_Atomic (Typ);
         Cprint_Node (Typ, Declaration => True);
         Write_Char (' ');
         Add_Star;
         Cprint_Node (Ent, Declaration => True);
         Check_Attributes (Ent);

      --  Generate an error on other cases

      else
         declare
            S : constant String := Entity_Kind'Image (Ekind (Typ));
         begin
            Error_Msg_Strlen := S'Length;
            Error_Msg_String (1 .. Error_Msg_Strlen) := S;
            Error_Msg_N ("unsupported type (~)", Typ);
         end;

         Need_Semicolon := False;
      end if;

      return Need_Semicolon;
   end Cprint_Type_Reference;

   ------------------------------
   -- Append_Subprogram_Prefix --
   ------------------------------

   procedure Append_Subprogram_Prefix (Spec : Node_Id) is
      function Name_String (Name : Name_Id) return String;
      --  Returns the name string associated with Name

      function New_Name_Id (Name : String) return Name_Id;
      --  Returns a Name_Id corresponding to the given name string

      -----------------
      -- Name_String --
      -----------------

      function Name_String (Name : Name_Id) return String is
      begin
         pragma Assert (Name /= No_Name);
         return Get_Name_String (Name);
      end Name_String;

      -----------------
      -- New_Name_Id --
      -----------------

      function New_Name_Id (Name : String) return Name_Id is
      begin
         for J in 1 .. Name'Length loop
            Name_Buffer (J) := Name (Name'First + (J - 1));
         end loop;

         Name_Len := Name'Length;
         return Name_Find;
      end New_Name_Id;

      --  Local variables

      Subp : constant Entity_Id := Unique_Defining_Entity (Spec);

   --  Start of processing for Append_Subprogram_Prefix

   begin
      if Is_Compilation_Unit (Subp) then
         declare
            Prefix    : constant String := "_ada_";
            Subp_Name : Name_Id := Chars (Subp);
            Subp_Str  : constant String := Name_String (Subp_Name);

         begin
            --  Do not append the prefix if already done as part of processing
            --  its declaration.

            if Subp_Str'Length <= Prefix'Length
              or else
                Subp_Str (Subp_Str'First ..
                          Subp_Str'First + Prefix'Length - 1) /= Prefix
            then
               Subp_Name := New_Name_Id ("_ada_" & Name_String (Subp_Name));
               Set_Chars (Subp, Subp_Name);
            end if;
         end;
      end if;
   end Append_Subprogram_Prefix;

   ----------------------
   -- Cprint_Type_Name --
   ----------------------

   procedure Cprint_Type_Name
     (Typ         : Entity_Id;
      Use_Typedef : Boolean := True) is
   begin
      --  Print typedef name if available unless inhibited

      if Use_Typedef then
         if Is_Packed_Array (Typ) then
            Cprint_Node (Packed_Array_Impl_Type (Typ));
         else
            Cprint_Node (Typ);
         end if;

      --  System.Address and descendants

      elsif Is_Descendant_Of_Address (Typ) then
         Write_Str ("void*");

      --  Discrete types

      elsif Is_Discrete_Type (Typ) and then Sloc (Typ) > Standard_Location then
         Write_Integer_Type
           (UI_To_Int (Esize (Typ)),
            Signed => not Is_Unsigned_Or_Modular_Type (Typ),
            Typ    => Typ);

      --  Unconstrained array type

      elsif Is_Array_Type (Typ) and then not Is_Constrained (Typ) then
         Warn ("unconstrained array not supported", Typ);
         Write_Str ("/* unconstrained array */void* ");

      --  Constrained array type

      elsif Is_Array_Type (Typ) and then Is_Constrained (Typ) then
         declare
            Indx : Node_Id;
            LBD  : Node_Id;
            UBD  : Node_Id;

         begin
            Cprint_Type_Name (Component_Type (Typ));

            --  Loop through subscripts

            Indx := First_Index (Typ);
            loop
               Write_Char ('[');
               LBD := Type_Low_Bound (Etype (Indx));
               UBD := Type_High_Bound (Etype (Indx));

               if Compile_Time_Known_Value (LBD) then
                  if Expr_Value (LBD) = 1 then
                     Cprint_Node (UBD);
                  else
                     Cprint_Difference (UBD, Expr_Value (LBD) - 1, B => False);
                  end if;
               else
                  Cprint_Difference (UBD, LBD, Minus_One_Min => True);
                  Write_Str (" + 1");
               end if;

               Write_Char (']');
               Next_Index (Indx);
               exit when No (Indx);
            end loop;
         end;

      --  Access type

      elsif Is_Access_Type (Typ)
        and then (Is_Discrete_Type (Designated_Type (Typ))
                    or else Is_Record_Type (Designated_Type (Typ)))
      then
         if Is_Record_Type (Designated_Type (Typ)) then
            Write_Str ("struct _");
         end if;

         Cprint_Type_Name (Designated_Type (Typ));
         Write_Char ('*');

      --  Otherwise assume we have typedef reference

      else
         Cprint_Node (Typ);
      end if;
   end Cprint_Type_Name;

   ------------------------------
   -- Declare_Enumeration_Type --
   ------------------------------

   procedure Declare_Enumeration_Type (Typ : Entity_Id) is
      Lit : Node_Id := First_Literal (Typ);

   begin
      pragma Assert (Present (Lit));
      Write_Str ("enum {");

      loop
         Write_Id (Lit);
         Write_Char ('=');
         Write_Uint (Enumeration_Rep (Lit));
         Next_Literal (Lit);

         exit when No (Lit);

         Write_Str (", ");
      end loop;

      Write_Str ("}");
   end Declare_Enumeration_Type;

   ------------------------------
   -- Declare_Subprogram_Types --
   ------------------------------

   procedure Declare_Subprogram_Types (N : Node_Id) is
      Designator : constant Entity_Id := Unique_Defining_Entity (N);
      Formal     : Node_Id;

   begin
      --  Loop through formals (including any Extra_Formals)

      if Nkind (N) in N_Entity and then Is_Itype (N) then
         Formal := First_Formal_With_Extras (N);
      else
         Formal := First_Formal_With_Extras (Unique_Defining_Entity (N));
      end if;

      while Present (Formal) loop
         Dump_Type (Etype (Formal));
         Next_Formal_With_Extras (Formal);
      end loop;

      if Ekind (Designator) = E_Function then
         Dump_Type (Etype (Designator));
      end if;

      if Last_Char = ';' then
         Write_Indent;
      end if;
   end Declare_Subprogram_Types;

   ---------------
   -- Dump_Type --
   ---------------

   procedure Dump_Type (Typ : Entity_Id) is
   begin
      if not Entity_Table.Get (Typ)
        and then Sloc (Typ) > Standard_Location
      then
         if Is_Itype (Typ)
           and then Ekind (Typ) = E_Record_Subtype
           and then not Entity_Table.Get (Etype (Typ))
         then
            Warn ("unsupported type, ignored", Typ);
            return;
         end if;

         if Is_Array_Type (Typ) then
            Dump_Type (Component_Type (Typ));

            if Is_Packed_Array (Typ) then
               Dump_Type (Packed_Array_Impl_Type (Typ));
            end if;
         end if;

         --  For private types the front end may assign different names to the
         --  entities of the partial and full view of private types, and the
         --  full view must be output before the partial view.

         if Is_Private_Type (Typ) then
            declare
               Full : constant Node_Id := Get_Full_View (Typ);
            begin
               if Full /= Typ then
                  Dump_Type (Get_Full_View (Typ));

                  --  When the names of the partial and full view differ and
                  --  the full view is an itype we cannot output its partial
                  --  view since in such case Cprint_Node [N_Defining_Identif]
                  --  will also output the name of the full view and otherwise
                  --  we would generate a duplicate C type declaration.

                  if not Name_Equals (Chars (Get_Full_View (Typ)), Chars (Typ))
                    and then not Is_Itype (Get_Full_View (Typ))
                  then
                     Cprint_Declare (Typ);
                  end if;
               else
                  Cprint_Declare (Typ);
               end if;
            end;
         else
            Cprint_Declare (Typ);
         end if;

         if Is_Access_Type (Typ) then
            declare
               N : constant Node_Id :=
                     Get_Full_View (Directly_Designated_Type (Typ));
            begin
               if Ekind (N) not in E_Subprogram_Type | E_Class_Wide_Type then
                  Dump_Type (N);
               end if;
            end;
         end if;
      end if;
   end Dump_Type;

   --------
   -- db --
   --------

   procedure db (S : String; N : Int) is
   begin
      Write_Eol;
      Write_Eol;
      Write_Str (">>>>>>>>> ");
      Write_Str (S);
      Write_Str (" N = ");
      Write_Int (N);
      Write_Str (" <<<<<<<<<");
      Write_Eol;
      Write_Eol;
   end db;

   ----------------
   -- First_Line --
   ----------------

   function First_Line (N : Node_Id) return Physical_Line_Number is
   begin
      Get_First_Last_Line (N);
      return FLCache_FL;
   end First_Line;

   -------------------
   -- Get_Full_View --
   -------------------

   function Get_Full_View (Id : Entity_Id) return Entity_Id is
   begin
      if Id /= Standard_Void_Type
        and then (Is_Type (Id) or else Ekind (Id) = E_Constant)
        and then Present (Full_View (Id))
      then
         return Full_View (Id);
      else
         return Id;
      end if;
   end Get_Full_View;

   -------------------------
   -- Get_First_Last_Line --
   -------------------------

   procedure Get_First_Last_Line (N : Node_Id) is
      Loc        : constant Source_Ptr := Sloc (N);
      First_Sloc : Source_Ptr;
      Last_Sloc  : Source_Ptr;

      function Process (N : Node_Id) return Traverse_Result;
      --  Process function for traversal

      procedure Traverse is new Traverse_Proc (Process);

      -------------
      -- Process --
      -------------

      function Process (N : Node_Id) return Traverse_Result is
         Loc : constant Source_Ptr := Sloc (N);

      begin
         if Loc > No_Location
           and then Get_Source_File_Index (Loc) = Current_Source_File
         then
            if First_Sloc = No_Location or else Loc < First_Sloc then
               First_Sloc := Loc;
            end if;

            if Last_Sloc = No_Location or else Loc > Last_Sloc then
               Last_Sloc := Loc;
            end if;
         end if;

         return OK;
      end Process;

   --  Start of processing for Get_First_Last_Line

   begin
      --  Nothing to do if this is cached value

      if N = FLCache_N then
         return;
      else
         FLCache_N := N;
      end if;

      --  If not from current source file, or no source location available,
      --  then set no line number results

      if Loc <= No_Location
        or else Get_Source_File_Index (Loc) /= Current_Source_File
      then
         FLCache_FL := No_Physical_Line_Number;
         FLCache_LL := No_Physical_Line_Number;
         return;
      end if;

      --  Otherwise do the traversal

      First_Sloc := No_Location;
      Last_Sloc  := No_Location;
      Traverse (N);

      if First_Sloc = No_Location then
         FLCache_FL := No_Physical_Line_Number;
      else
         FLCache_FL := Get_Physical_Line_Number (First_Sloc);
      end if;

      if Last_Sloc = No_Location then
         FLCache_LL := No_Physical_Line_Number;
      else
         FLCache_LL := Get_Physical_Line_Number (Last_Sloc);
      end if;

      FLCache_N := N;
   end Get_First_Last_Line;

   -------------------------------------
   -- Has_Or_Inherits_Enum_Rep_Clause --
   -------------------------------------

   function Has_Or_Inherits_Enum_Rep_Clause (E : Entity_Id) return Boolean is
      Typ    : Entity_Id := Get_Full_View (E);
      Result : Boolean   := Has_Enumeration_Rep_Clause (Typ);

   begin
      while Get_Full_View (Etype (Typ)) /= Typ loop
         Typ    := Get_Full_View (Etype (Typ));
         Result := Result or Has_Enumeration_Rep_Clause (Typ);
      end loop;

      return Result;
   end Has_Or_Inherits_Enum_Rep_Clause;

   ----------
   -- Hash --
   ----------

   function Hash (N : Node_Id) return Header_Num is
   begin
      return Header_Num (1 + N mod Node_Id (Header_Num'Last));
   end Hash;

   ------------------
   -- Indent_Begin --
   ------------------

   procedure Indent_Begin is
   begin
      Indent := Indent + 2;
   end Indent_Begin;

   ----------------
   -- Indent_End --
   ----------------

   procedure Indent_End is
   begin
      Indent := Indent - 2;
   end Indent_End;

   ----------------------
   -- In_Instantiation --
   ----------------------

   function In_Instantiation (S : Source_Ptr) return Boolean is
      SI : constant Source_File_Index := Get_Source_File_Index (S);
   begin
      return Instantiation (SI) /= No_Location;
   end In_Instantiation;

   -------------------------------
   -- Is_Out_Mode_Access_Formal --
   -------------------------------

   function Is_Out_Mode_Access_Formal (E : Node_Id) return Boolean is
   begin
      return Is_Formal (E)
        and then Is_Access_Type (Etype (E))
        and then Ekind (E) in E_In_Out_Parameter | E_Out_Parameter;
   end Is_Out_Mode_Access_Formal;

   ---------------------
   -- Is_Packed_Array --
   ---------------------

   function Is_Packed_Array (Typ : Entity_Id) return Boolean is
   begin
      return Is_Array_Type (Typ)
        and then Present (Packed_Array_Impl_Type (Typ));
   end Is_Packed_Array;

   -------------------------------
   -- Is_Simple_Unchecked_Union --
   -------------------------------

   function Is_Simple_Unchecked_Union (Typ : Entity_Id) return Boolean is
   begin
      return Is_Unchecked_Union (Typ)
         and then Nkind (Declaration_Node (Typ)) = N_Full_Type_Declaration
         and then
           (No (Component_List (Type_Definition (Declaration_Node (Typ))))
             or else No (First (Component_Items (Component_List
                          (Type_Definition (Declaration_Node (Typ)))))));
   end Is_Simple_Unchecked_Union;

   ---------------------------------------
   -- Is_Supported_Variable_Size_Record --
   ---------------------------------------

   function Is_Supported_Variable_Size_Record
     (Typ : Entity_Id) return Boolean
   is
      Rng : Node_Id;

   begin
      if Is_Record_Type (Typ)
        and then Has_Discriminants (Typ)
        and then Has_Per_Object_Constraint (Last_Field (Typ))
        and then Ekind (Etype (Last_Field (Typ))) = E_Array_Subtype
      then
         Rng := First_Index (Etype (Last_Field (Typ)));

         --  We can compute the size only when the index specifies a range

         if Nkind (Rng) = N_Range then
            return True;
         end if;
      end if;

      return False;
   end Is_Supported_Variable_Size_Record;

   ---------------------------------
   -- Is_Unsigned_Or_Modular_Type --
   ---------------------------------

   function Is_Unsigned_Or_Modular_Type (Typ : Entity_Id) return Boolean is
   begin
      return Is_Unsigned_Type (Typ) or else Is_Modular_Integer_Type (Typ);
   end Is_Unsigned_Or_Modular_Type;

   ----------------
   -- Last_Field --
   ----------------

   function Last_Field (Typ : Node_Id) return Node_Id is
      Field  : Node_Id := First_Entity (Typ);
      Result : Node_Id := Empty;

   begin
      while Present (Field) loop
         if Is_Object (Field) then
            Result := Field;
         end if;

         Next_Entity (Field);
      end loop;

      return Result;
   end Last_Field;

   ---------------
   -- Last_Line --
   ---------------

   function Last_Line (N : Node_Id) return Physical_Line_Number is
   begin
      Get_First_Last_Line (N);
      return FLCache_LL;
   end Last_Line;

   -----------------------------
   -- Output_Anon_Struct_Name --
   -----------------------------

   procedure Output_Anon_Struct_Name (N : Node_Id) is
      Var_Part  : constant Node_Id := Parent (N);
      Var       : Node_Id;
      Var_Count : Uint := Uint_1;

   begin
      pragma Assert (Nkind (N) = N_Variant);
      pragma Assert (List_Length (Variants (Var_Part)) > 1);

      Write_Str (Anon_Struct_Prefix);

      Var := First (Variants (Var_Part));
      while Present (Var) and then Var /= N loop
         Var_Count := Var_Count + 1;
         Next (Var);
      end loop;

      Write_Uint (Var_Count);
   end Output_Anon_Struct_Name;

   ------------------------------
   -- Output_Packed_Array_Type --
   ------------------------------

   procedure Output_Packed_Array_Type (Typ : Node_Id) is
      Pack : Node_Id;
   begin
      if Is_Packed_Array (Typ) then
         Pack := Packed_Array_Impl_Type (Typ);

         if not Entity_Table.Get (Pack) then
            Cprint_Declare (Pack);
            Write_Indent;
         end if;
      end if;
   end Output_Packed_Array_Type;

   ------------------
   -- Pass_Pointer --
   ------------------

   function Pass_Pointer (Ent : Entity_Id) return Boolean is
      Typ : constant Entity_Id := Get_Full_View (Etype (Ent));

   begin
      if Is_Array_Type (Typ) then
         return False;

      --  Pass records by reference when using the default mechanism, otherwise
      --  this will cause an inefficient pass C struct by copy which is not
      --  what users expect by default.

      elsif Is_Record_Type (Typ)
        and then Mechanism (Ent) = Default_Mechanism
      then
         return True;

      elsif Ekind (Ent) in E_In_Out_Parameter | E_Out_Parameter then
         return True;

      --  Pass "flexible arrays" (arrays whose size is determined by a
      --  discriminant) by reference.

      elsif Has_Discriminants (Typ)
        and then Ekind (Etype (Last_Field (Typ))) = E_Array_Subtype
      then
         return True;
      else
         return Mechanism (Ent) = By_Reference;
      end if;
   end Pass_Pointer;

   ---------------------
   -- Register_Entity --
   ---------------------

   procedure Register_Entity (E : Entity_Id) is
   begin
      pragma Assert (Nkind (E) in N_Entity);
      Entity_Table.Set (E, True);
   end Register_Entity;

   -----------------
   -- Source_Dump --
   -----------------

   procedure Source_Dump is
      procedure Cprint_Library_Item (U : Node_Id);
      --  Print C code for unit U

      function File_To_Define (File : String) return String;
      --  Return a C define name from a given filename File

      -------------------------
      -- Cprint_Library_Item --
      -------------------------

      procedure Cprint_Library_Item (U : Node_Id) is
         procedure Gen_Define_Source_File;
         --  Define macro associated with the current source file

         procedure Gen_End_Define_Source_File;
         --  Close the definition of the macro associated with the current
         --  source file

         ----------------------------
         -- Gen_Define_Source_File --
         ----------------------------

         procedure Gen_Define_Source_File is
            Define : constant String :=
                       File_To_Define
                         (Get_Name_String (File_Name (Current_Source_File)));

         begin
            Write_Str ("#ifndef ");
            Write_Str (Define);
            Write_Eol;
            Write_Str ("#define ");
            Write_Str (Define);
            Write_Eol;
         end Gen_Define_Source_File;

         --------------------------------
         -- Gen_End_Define_Source_File --
         --------------------------------

         procedure Gen_End_Define_Source_File is
            Define : constant String :=
                       File_To_Define
                         (Get_Name_String (File_Name (Current_Source_File)));

         begin
            Write_Str ("#endif /* ");
            Write_Str (Define);
            Write_Str (" */");
            Write_Eol;
         end Gen_End_Define_Source_File;

         --  Local variables

         Current_Unit     : Unit_Number_Type;
         Compilation_Unit : Node_Id;

      --  Start of processing for Cprint_Library_Item

      begin
         --  Ignore Standard and ASCII packages

         if Sloc (U) <= Standard_Location then
            return;
         end if;

         Compilation_Unit := Parent (U);
         Current_Unit := Get_Cunit_Unit_Number (Compilation_Unit);
         Current_Source_File := Source_Index (Current_Unit);
         Next_Line_To_Print := 1;

         --  For library level subprogram bodies that act as their own spec
         --  generate their declaration in the .h file. Needed to avoid the
         --  C warning on missing prototype.

         if Nkind (U) = N_Subprogram_Body and then Acts_As_Spec (U) then
            Gen_Define_Source_File;
            Cprint_Node (Specification (U));
            Write_Char (';');
            Write_Eol;
            Gen_End_Define_Source_File;
         end if;

         if Nkind (U) not in N_Package_Declaration | N_Subprogram_Declaration
         then
            return;
         end if;

         Write_Eol;
         Gen_Define_Source_File;

         --  Handle Aux_Decls_Node

         Cprint_Opt_Node_List
           (Declarations (Aux_Decls_Node (Compilation_Unit)));

         --  Output C text to file

         Cprint_Node (U);

         --  Finish handling Aux_Decls_Node

         Cprint_Opt_Node_List (Actions (Aux_Decls_Node (Compilation_Unit)));
         Cprint_Opt_Node_List
           (Pragmas_After (Aux_Decls_Node (Compilation_Unit)));

         --  Ensure of terminating EOL

         Write_Eol;
         Gen_End_Define_Source_File;
      end Cprint_Library_Item;

      --------------------
      -- File_To_Define --
      --------------------

      function File_To_Define (File : String) return String is
         Result : String (File'Range);
      begin
         for J in File'Range loop
            case File (J) is
               when 'A' .. 'Z' | '0' .. '9' | '_' =>
                  Result (J) := File (J);
               when 'a' .. 'z' =>
                  Result (J) := Fold_Upper (File (J));
               when others =>
                  Result (J) := '_';
            end case;
         end loop;

         return Result;
      end File_To_Define;

      --------------------
      -- Walk_All_Units --
      --------------------

      procedure Walk_All_Units is
        new Sem.Walk_Library_Items (Action => Cprint_Library_Item);

   --  Start of processing for Source_Dump

   begin
      --  Bump line length limit to avoid too many line drift when using -g
      --  to correlate Ada and C code.

      Sprint_Line_Limit := 120;

      --  Initialize constants for Write_Uint

      LNegInt  := -(Uint_2 ** (ints - 1));
      LPosInt  := abs (LNegInt + 1);
      LNegLong := -(Uint_2 ** (longs - 1));
      LPosLong := abs (LNegLong + 1);
      LNegLL   := -(Uint_2 ** (lls - 1));
      LPosLL   := abs (LNegLL + 1);

      LPosU    := (Uint_2 ** ints) - 1;
      LNegU    := -LPosU;
      LPosUL   := (Uint_2 ** longs) - 1;
      LNegUL   := -LPosUL;
      LPosULL  := (Uint_2 ** lls) - 1;
      LNegULL  := -LPosULL;

      --  Dump C file

      Current_Source_File := Main_Source_File;

      --  Include content of "standard.ads.h" to file

      declare
         FD   : File_Descriptor;
         Hi   : Source_Ptr;
         Lo   : Source_Ptr;
         Text : Source_Buffer_Ptr;

      begin
         Read_Source_File (Name_Find ("standard.ads.h"), 0, Hi, Text, FD);

         if Null_Source_Buffer_Ptr (Text) then
            Write_Line
              ("fatal error, run-time library not installed correctly");

            if FD = Osint.Null_FD then
               Write_Line ("cannot locate file standard.ads.h");
            else
               Write_Line ("no read access for file standard.ads.h");
            end if;

            raise Unrecoverable_Error;
         end if;

         --  Further output will be done in the C file, unless -gnatd.Y is set
         --  in which case output goes to stdout, for debugging purposes.

         if not Debug_Flag_Dot_YY then
            Create_H_File;
            Set_Output (Output_FD);
         end if;

         --  Independently of the value of -gnatd.Y the following output
         --  is generated for the header file.

         if Debugger_Level > 0 then
            Write_Str ("#line 1 ""standard.ads.h""");
            Write_Eol;
         end if;

         Lo := 0;

         --  Remove header in generated code

         if Text'Length >= 2 and then Text (0 .. 1) = "/*" then
            for J in 2 .. Hi loop
               if Text (J) = '/' and Text (J - 1) = '*' then
                  Lo := J + 1;

                  while Text (Lo) = ASCII.LF or Text (Lo) = ASCII.CR loop
                     Lo := Lo + 1;
                  end loop;

                  exit;
               end if;
            end loop;
         end if;

         for J in Lo .. Hi - 1 loop
            Write_Char (Text (J));
         end loop;
      end;

      --  Dump all units to generate a self contained C file

      Walk_All_Units;

      --  Close the C file

      if not Debug_Flag_Dot_YY then
         Close_H_File;
         Set_Standard_Output;

         --  Eliminate duplicated errors and remove deleted warnings

         Errout.Finalize (Last_Call => False);

         --  Delete .h file in case of errors generated during code
         --  generation, unless -gnatd.4 is set.

         if Compilation_Errors and not Debug_Flag_Dot_4 then
            Delete_H_File;
         end if;
      end if;
   end Source_Dump;

   ----------
   -- Warn --
   ----------

   procedure Warn (Msg : String; N : Node_Or_Entity_Id) is
   begin
      if not Is_Predefined_Unit (Get_Source_Unit (Find_Enclosing_Scope (N)))
      then
         Error_Msg_N (Msg & "??!!", N);
      end if;
   end Warn;

   -----------------------
   -- Write_C_Char_Code --
   -----------------------

   Hex : constant array (Char_Code range 0 .. 15) of Character :=
     "0123456789abcdef";

   procedure Write_C_Char_Code (CC : Char_Code) is
      C : Character;
   begin
      --  For now, output wide characters simply as ?

      if CC > 255 then
         Write_Char ('?');
         return;
      end if;

      C := Character'Val (CC);

      --  Remaining characters in range 0 .. 255, output with most appropriate
      --  C (escape) sequence.

      case C is
         when ASCII.BS =>
            Write_Str ("\b");

         when ASCII.FF =>
            Write_Str ("\f");

         when ASCII.LF =>
            Write_Str ("\n");

         when ASCII.CR =>
            Write_Str ("\r");

         when ASCII.HT =>
            Write_Str ("\t");

         when ASCII.VT =>
            Write_Str ("\v");

         when ' ' .. '~' =>
            if C in '\' | '"' | ''' then
               Write_Char ('\');
            end if;

            Write_Char (C);

         when others =>
            Write_Str ("\x");
            Write_Char (Hex (CC / 16));
            Write_Char (Hex (CC mod 16));
      end case;
   end Write_C_Char_Code;

   --------------
   -- Write_Id --
   --------------

   procedure Write_Id (N : Node_Id) is
      function Is_C_Keyword (Name : Name_Id) return Boolean;
      --  Return True if Name is a C keyword

      function Is_Qualified (Name : Name_Id) return Boolean;
      --  Return True if Name is already fully qualified

      ------------------
      -- Is_C_Keyword --
      ------------------

      function Is_C_Keyword (Name : Name_Id) return Boolean is
      begin
         Get_Name_String (Name);

         for J in 1 .. Name_Len loop
            Name_Buffer (J) := Fold_Lower (Name_Buffer (J));
         end loop;

         declare
            Str_Name : String renames Name_Buffer (1 .. Name_Len);
         begin
            --  No need to check C keywords which are also Ada reserved words
            --  since (if present) they were rejected by the Ada front end.
            --  Those keywords are: case do else for goto if return while.

            return Str_Name = "auto"
              or else Str_Name = "bool"
              or else Str_Name = "break"
              or else Str_Name = "char"
              or else Str_Name = "const"
              or else Str_Name = "continue"
              or else Str_Name = "default"
              or else Str_Name = "double"
              or else Str_Name = "enum"
              or else Str_Name = "extern"
              or else Str_Name = "float"
              or else Str_Name = "int"
              or else Str_Name = "long"
              or else Str_Name = "register"
              or else Str_Name = "short"
              or else Str_Name = "signed"
              or else Str_Name = "sizeof"
              or else Str_Name = "static"
              or else Str_Name = "struct"
              or else Str_Name = "switch"
              or else Str_Name = "typedef"
              or else Str_Name = "union"
              or else Str_Name = "unsigned"
              or else Str_Name = "void"
              or else Str_Name = "volatile";
         end;
      end Is_C_Keyword;

      ------------------
      -- Is_Qualified --
      ------------------

      function Is_Qualified (Name : Name_Id) return Boolean is
      begin
         Get_Name_String (Name);

         --  Names starting with an upper-case letter are not qualified

         if Name_Buffer (1) in 'A' .. 'Z' then
            return False;

         else
            --  Names containing __ are qualified, others aren't

            for J in 2 .. Name_Len loop
               if Name_Buffer (J) = '_' and then Name_Buffer (J - 1) = '_' then
                  return True;
               end if;
            end loop;

            return False;
         end if;
      end Is_Qualified;

   --  Start of processing for Write_Id

   begin
      --  Case of a defining identifier

      if Nkind (N) = N_Defining_Identifier then

         --  Itypes defined in package specs are propagated to the units
         --  depending on them through with clauses and do not always have
         --  a fully expanded name. This looks like a bug in the front end,
         --  which we workaround here for now???

         if Is_Itype (N) then

            --  Minimize cases where we add a prefix explicitly, to avoid
            --  generating pkg__pkg__Txxs instead of pkg__Txxs when the
            --  name has already been expanded.

            if not Is_Qualified (Chars (N)) then
               Write_Name (Chars (Enclosing_Package_Or_Subprogram (N)));
               Write_Str ("__");
            end if;

            Write_Name (Chars (N));

         --  If defining identifier has an interface name (and no address
         --  clause), then we output the interface name.

         elsif (Is_Imported (N) or else Is_Exported (N))
           and then Present (Interface_Name (N))
           and then No (Address_Clause (N))
         then
            String_To_Name_Buffer (Strval (Interface_Name (N)));
            Write_Str (Name_Buffer (1 .. Name_Len));

         --  Handle renamings of enumeration literals

         elsif Ekind (N) = E_Enumeration_Literal then
            Write_Name (Chars (Ultimate_Alias (N)));

         --  Change names that match C keywords except when the reference
         --  an entity defined in Standard (i.e. Float or Unsigned) since
         --  they correspond exactly with the C types with such name.

         elsif Scope (N) /= Standard_Standard
           and then Is_C_Keyword (Chars (N))
         then
            Write_Name (Chars (N));
            Write_Str ("_");

         --  If no interface name (or inactive because there was an address
         --  clause), then just output the Chars name.

         else
            Write_Name (Chars (N));
         end if;

      --  Case of selector of an expanded name where the expanded name has
      --  an associated entity, output this entity. Check that the entity
      --  or associated node is of the right kind, see above.

      elsif Nkind (Parent (N)) = N_Expanded_Name
        and then Selector_Name (Parent (N)) = N
        and then Present (Entity_Or_Associated_Node (Parent (N)))
        and then Nkind (Entity (Parent (N))) in N_Entity
      then
         Write_Id (Entity (Parent (N)));

      --  For enumeration literal, print representation value

      elsif Nkind (N) in N_Has_Entity
        and then Present (Entity (N))
        and then Ekind (Entity (N)) = E_Enumeration_Literal
      then
         Write_Uint (Enumeration_Rep (Entity (N)), Column_Check => False);

      --  For any other node with an associated entity, output entity name

      elsif Nkind (N) in N_Has_Entity
        and then Present (Entity_Or_Associated_Node (N))
        and then Nkind (Entity_Or_Associated_Node (N)) in N_Entity
      then
         if Is_Private_Type (Entity (N)) then
            Write_Id (Get_Full_View (Entity (N)));
         else
            Write_Id (Entity (N));
         end if;

      --  All other cases, we just print the Chars field

      else
         Write_Name (Chars (N));
      end if;
   end Write_Id;

   ------------------
   -- Write_Indent --
   ------------------

   procedure Write_Indent is
   begin
      if Column > 1 then
         Write_Eol;
      end if;

      for J in 1 .. Indent loop
         Write_Char (' ');
      end loop;
   end Write_Indent;

   ----------------------
   -- Write_Indent_Str --
   ----------------------

   procedure Write_Indent_Str (S : String) is
   begin
      Write_Indent;
      Write_Str (S);
   end Write_Indent_Str;

   ------------------------
   -- Write_Integer_Type --
   ------------------------

   procedure Write_Integer_Type
     (Siz : Int; Signed : Boolean; Typ : Entity_Id := Empty)
   is
      Done : Boolean := False;

      procedure Dump_Type (S : String);
      --  Dump the given type string and set Done to True

      ---------------
      -- Dump_Type --
      ---------------

      procedure Dump_Type (S : String) is
      begin
         Write_Str_Col_Check (S);
         Done := True;
      end Dump_Type;

   begin
      if Present (Typ)
        and then Get_Name_String (Chars (Scope (Typ))) = "interfaces__c"
      then
         --  Map some types in Interfaces.C directly to correspond C types.
         --  This is important in particular since "int" and "long" are
         --  incompatible types, so we want e.g. "unsigned_long" to map to
         --  "unsigned long" and not to "unsigned_32".

         declare
            Name : constant String := Get_Name_String (Chars (Typ));
         begin
            if Name = "interfaces__c__long" then
               Dump_Type ("long");
            elsif Name = "interfaces__c__long_long" then
               Dump_Type ("long long");
            elsif Name = "interfaces__c__unsigned_short" then
               Dump_Type ("unsigned short");
            elsif Name = "interfaces__c__unsigned_long" then
               Dump_Type ("unsigned long");
            elsif Name = "interfaces__c__unsigned_long_long" then
               Dump_Type ("unsigned long long");
            end if;

            if Done then
               return;
            end if;
         end;
      end if;

      if Signed then
         Write_Str_Col_Check ("integer_");
      else
         Write_Str_Col_Check ("unsigned_");
      end if;

      if Siz <= 8 then
         Write_Int (8);
      elsif Siz <= 16 then
         Write_Int (16);
      elsif Siz <= 32 then
         Write_Int (32);
      else
         Write_Int (64);
      end if;
   end Write_Integer_Type;

   --------------------------
   -- Write_Name_Col_Check --
   --------------------------

   procedure Write_Name_Col_Check (N : Name_Id) is
   begin
      Get_Name_String (N);
      Write_Str_Col_Check (Name_Buffer (1 .. Name_Len));
   end Write_Name_Col_Check;

   -----------------------
   -- Write_Param_Specs --
   -----------------------

   procedure Write_Param_Specs (N : Node_Id) is
      Formal : Node_Id;

   begin
      Write_Char ('(');

      --  Loop through formals (including any Extra_Formals)

      if Nkind (N) in N_Entity and then Is_Itype (N) then
         Formal := First_Formal_With_Extras (N);
      else
         Formal := First_Formal_With_Extras (Unique_Defining_Entity (N));
      end if;

      if No (Formal) then
         Write_Str ("void");
      else
         --  Handle dispatch table entities since the are itypes whose formals
         --  have no parent attribute.

         if Nkind (N) = N_Defining_Identifier
           and then Is_Dispatch_Table_Entity (N)
         then
            loop
               --  Output next formal

               declare
                  Typ : constant Entity_Id := Get_Full_View (Etype (Formal));
                  Ign : Boolean;
                  pragma Unreferenced (Ign);

               begin
                  pragma Assert (Is_Itype (N)
                    and then Ekind (N) = E_Subprogram_Type
                    and then No (Parent (Formal)));

                  if (Is_Record_Type (Typ)
                       or else Is_Array_Type (Typ)
                       or else Is_Descendant_Of_Address (Typ))
                    and then Ekind (Formal) = E_In_Parameter
                  then
                     Write_Str ("const ");
                  end if;

                  Ign :=
                    Cprint_Object_Reference
                      (Formal, Add_Access => Pass_Pointer (Formal));
               end;

               Next_Formal_With_Extras (Formal);
               exit when No (Formal);

               Write_Str (", ");
            end loop;

         --  General case

         else
            loop
               --  If the parent of this formal is an N_Parameter_Specification
               --  node then we just print that node, and that takes care of
               --  dealing with * for IN OUT and several other issues of
               --  complex parameters.

               if Nkind (Parent (Formal)) = N_Parameter_Specification then
                  Cprint_Node (Parent (Formal));

               --  Otherwise we have a normal IN parameter (typically an extra
               --  formal case), and we print the type and the parameter name
               --  in C style.

               else
                  --  Tagged types are passed by reference

                  if Is_Tagged_Type (Etype (Formal)) then
                     Cprint_Type_Name (Etype (Formal));
                     Write_Char ('*');
                  else
                     Cprint_Type_Name (Etype (Formal));
                  end if;

                  Write_Char (' ');
                  Write_Name_Col_Check (Chars (Formal));
               end if;

               --  Move to next formal

               Next_Formal_With_Extras (Formal);
               exit when No (Formal);

               Write_Str (", ");
            end loop;
         end if;
      end if;

      Write_Char (')');
   end Write_Param_Specs;

   ------------------------
   -- Write_Source_Lines --
   ------------------------

   procedure Write_Source_Lines (N : Node_Id) is
   begin
      if not Check_Sloc (Sloc (N)) then
         return;
      end if;

      Write_Source_Lines (First_Line (N), Last_Line (N));
   end Write_Source_Lines;

   procedure Write_Source_Lines (From, To : Physical_Line_Number) is
      Src : constant Source_Buffer_Ptr := Source_Text (Current_Source_File);

      function Is_Comment_Line (L : Physical_Line_Number) return Boolean;
      --  Returns true if line L is a comment line or blank line

      procedure Write_Line_Directive (L : Physical_Line_Number);
      --  Write line directive for line L, no effect if L is a comment line

      procedure Write_Source_Line (L : Physical_Line_Number);
      --  Write source line L as C comment, no effect if L is a comment line.

      ---------------------
      -- Is_Comment_Line --
      ---------------------

      function Is_Comment_Line (L : Physical_Line_Number) return Boolean is
         Scn : Source_Ptr;

      begin
         Scn := Line_Start (L, Current_Source_File);
         while Src (Scn) = ' ' or else Src (Scn) = ASCII.HT loop
            Scn := Scn + 1;
         end loop;

         return Src (Scn) in Line_Terminator
           or else Src (Scn .. Scn + 1) = "--";
      end Is_Comment_Line;

      --------------------------
      -- Write_Line_Directive --
      --------------------------

      procedure Write_Line_Directive (L : Physical_Line_Number) is
      begin
         --  No #line directives for comments or if no -g set

         if Debugger_Level = 0 or else Is_Comment_Line (L) then
            return;
         end if;

         if Column /= 1 then
            Write_Eol;
         end if;

         Write_Str ("#line ");
         Write_Int (Int (L));
         Write_Str (" """);
         Write_Str (Get_Name_String (File_Name (Current_Source_File)));
         Write_Char ('"');
         Write_Eol;
      end Write_Line_Directive;

      -----------------------
      -- Write_Source_Line --
      -----------------------

      First_Call : Boolean := True;

      procedure Write_Source_Line (L : Physical_Line_Number) is
         Scn : Source_Ptr;

      begin
         if Is_Comment_Line (L) then
            return;
         end if;

         if First_Call then
            if Column /= 1 then
               Write_Eol;
            end if;

            First_Call := False;
         end if;

         Write_Eol;
         Write_Str ("/* ");
         Write_Int (Int (L));
         Write_Str (": ");

         Scn := Line_Start (L, Current_Source_File);
         while Src (Scn) not in Line_Terminator loop
            Write_Char (Src (Scn));
            Scn := Scn + 1;
         end loop;

         Write_Str (" */");
      end Write_Source_Line;

      --  Local Variables

      From_Line : Physical_Line_Number := From;
      To_Line   : Physical_Line_Number := To;
      --  Effective from and to lines as adjusted below

   --  Start of processing for Write_Source_Lines

   begin
      --  Deal with no line number values

      if From_Line = No_Physical_Line_Number then
         if To_Line = No_Physical_Line_Number then
            return;
         else
            From_Line := To_Line;
         end if;
      end if;

      if To_Line = No_Physical_Line_Number then
         To_Line := From_Line;
      end if;

      --  If some lines already dealt with, adjust From_Line

      if Next_Line_To_Print > From_Line then
         From_Line := Next_Line_To_Print;
      end if;

      --  Return if all lines already printed. Adjust #line directive before
      --  to ensure that we resync the #line info.

      if From_Line > To_Line then
         Write_Line_Directive (To_Line);
         return;
      end if;

      --  If we are in Dump_Source_Text mode, and there are unprinted source
      --  lines before the first line for the current construct, print these
      --  source lines, but without line directives.

      if Dump_Source_Text and then Next_Line_To_Print < From_Line then
         loop
            Write_Source_Line (Next_Line_To_Print);
            Next_Line_To_Print := Next_Line_To_Print + 1;
            exit when Next_Line_To_Print = From_Line;
         end loop;
      end if;

      --  If we are in Dump_Source_Text mode, then print the source lines for
      --  the current construct, preceded by a blank line.

      if Dump_Source_Text then
         for J in From_Line .. To_Line loop
            Write_Source_Line (J);
         end loop;
      end if;

      --  Write line directive for the last line, no need to output multiple
      --  line directives.

      Write_Line_Directive (To_Line);

      --  Note all lines up to To processed and we are done

      Next_Line_To_Print := To_Line + 1;
   end Write_Source_Lines;

   -------------------------
   -- Write_Str_Col_Check --
   -------------------------

   procedure Write_Str_Col_Check (S : String) is
   begin
      if Int (S'Last) + Column > Sprint_Line_Limit then
         Write_Indent_Str ("  ");

         if S (S'First) = ' ' then
            Write_Str (S (S'First + 1 .. S'Last));
         else
            Write_Str (S);
         end if;

      else
         Write_Str (S);
      end if;
   end Write_Str_Col_Check;

   ----------------
   -- Write_Uint --
   ----------------

   --  Note: we go out of our way to be compatible with ancient versions of C
   --  here, since we anticipate the output being compiled on such compilers.

   procedure Write_Uint
     (U            : Uint;
      Column_Check : Boolean := True;
      Modular      : Boolean := False)
   is
      DDH : constant Nat := UI_Decimal_Digits_Hi (U);

      procedure Check_Column (Val : Nat);
      pragma Inline (Check_Column);
      --  Call Col_Check if Column_Check is True, otherwise do nothing

      ------------------
      -- Check_Column --
      ------------------

      procedure Check_Column (Val : Nat) is
      begin
         if Column_Check then
            Col_Check (Val);
         end if;
      end Check_Column;

   --  Start of processing for Write_Uint

   begin
      --  Output largest negative int value as (-X-1) where X is largest
      --  positive int value, to avoid generating out of range int value.

      if U = LNegInt then
         Check_Column (DDH + 4);
         Write_Char ('(');
         UI_Write (U + 1, Decimal);
         Write_Str ("-1)");

      --  Most common case of in int range other than largest neg number

      elsif LNegInt < U and then U <= LPosInt then
         Check_Column (DDH);
         UI_Write (U, Decimal);

         if Modular then
            Write_Char ('U');
         end if;

      --  Output largest negative long value as (-XL-1) where X is largest
      --  positive long value, to avoid generating out of range long value.

      --  This is also the same for 32-bit architectures; the "U = LNegLong"
      --  comparison is False on these architectures because the number of
      --  digits used to represent both quantities differs and therefore the
      --  result of their multiword comparison is False (see Uintp.UI_Ne).

      elsif U = LNegLong
        or else (ints = longs and then U = LNegLL)
      then
         Check_Column (DDH + 5);
         Write_Char ('(');
         UI_Write (U + 1, Decimal);
         Write_Str ("L-1)");

      --  If in range of unsigned but not int, output with suffix U

      elsif LNegU <= U and then U <= LPosU then
         Check_Column (DDH + 1);
         UI_Write (U, Decimal);
         Write_Char ('U');

      --  If in range of long then output with suffix L

      elsif LNegLong < U and then U <= LPosLong then
         Check_Column (DDH + 1);
         UI_Write (U, Decimal);
         Write_Char ('L');

         if Modular then
            Write_Char ('U');
         end if;

      --  Remaining processing depends on whether we are allowing long long,
      --  which is controlled by restriction No_Long_Long_Integers.

      else
         --  Long_Long_Integer not allowed

         if Restriction_Active (No_Long_Long_Integers) then

            --  We must be in range of long unsigned, output with suffix LU

            if LNegUL <= U and then U <= LPosUL then
               Check_Column (DDH + 2);
               UI_Write (U, Decimal);
               Write_Str ("LU");

            --  Anything else should be impossible!

            else
               raise Program_Error;
            end if;

         --  Long_Long_Integer is allowed

         else
            --  If in range of long long, output with suffix LL. Note that we
            --  do not bother with largest negative number case here. We assume
            --  that if long long is allowed, the compiler is more modern.

            if LNegLL <= U and then U <= LPosLL then
               Check_Column (DDH + 2);
               UI_Write (U, Decimal);
               Write_Str ("LL");

               if Modular then
                  Write_Char ('U');
               end if;

            --  If in range of long long unsigned, output with suffix LLU

            elsif LNegULL <= U and then U <= LPosULL then
               Check_Column (DDH + 3);
               UI_Write (U, Decimal);
               Write_Str ("LLU");

            --  Anything else is capped to LPosULL. This can happen when
            --  outputing an unconstrained array indexed by Long_Long_Integer,
            --  see e.g. Ada.Streams.Stream_Element_Array

            else
               Check_Column (DDH + 2);
               UI_Write (LPosULL, Decimal);
               Write_Str ("LLU");
            end if;
         end if;
      end if;
   end Write_Uint;

   ---------------------------
   -- Write_Ureal_Col_Check --
   ---------------------------

   procedure Write_Ureal_Col_Check (Node : Node_Id) is
      type T_Mode is (Check_Orig_Expr, Output_Orig_Expr, Output_Number);

      function Has_Original_Node (N : Node_Id) return Boolean
        renames Is_Rewrite_Substitution;
      --  Return True if the original node of N is available

      procedure Output_Original_Expression
        (Expr    : Node_Id;
         Success : out Boolean;
         Mode    : T_Mode);
      --  Traverse the Original_Node chain to generate the original expression
      --  associated with Expr. When Mode is Check_Orig_Expr it checks if the
      --  original expression can be successfully generated and reports such
      --  result on Success; when Mode is Output_Orig_Expr it takes care of
      --  sending to the output the original expression.

      procedure Write_Real_Number_Col_Check
        (Node    : Node_Id;
         Success : out Boolean;
         Mode    : T_Mode);
      --  When Mode is Check_Orig_Expr this routine checks if the real number
      --  in Node can be directly output in C (that is, without normalization
      --  or dependency on pow()) and reports it on Success; when Mode is set
      --  to Output the number is sent to the output.

      --------------------------------
      -- Output_Original_Expression --
      --------------------------------

      procedure Output_Original_Expression
        (Expr    : Node_Id;
         Success : out Boolean;
         Mode    : T_Mode)
      is
         procedure Output_Close_Parenthesis (Node : Node_Id);
         --  Output all the close parenthesis associated with Node

         procedure Output_Open_Parenthesis (Node : Node_Id);
         --  Output all the opening parenthesis associated with Node

         function Stop_Searching_Original_Node (N : Node_Id) return Boolean;
         --  Return True if N is a node that we need to process to output
         --  the original expression.

         ------------------------------
         -- Output_Close_Parenthesis --
         ------------------------------

         procedure Output_Close_Parenthesis (Node : Node_Id) is
         begin
            if Mode /= Check_Orig_Expr then
               for J in 1 .. Paren_Count (Node) loop
                  Write_Char (')');
               end loop;
            end if;
         end Output_Close_Parenthesis;

         -----------------------------
         -- Output_Open_Parenthesis --
         -----------------------------

         procedure Output_Open_Parenthesis (Node : Node_Id) is
         begin
            if Mode /= Check_Orig_Expr then
               for J in 1 .. Paren_Count (Node) loop
                  Write_Char ('(');
               end loop;
            end if;
         end Output_Open_Parenthesis;

         ----------------------------------
         -- Stop_Searching_Original_Node --
         ----------------------------------

         function Stop_Searching_Original_Node (N : Node_Id) return Boolean is
         begin
            return Nkind (N) in N_Binary_Op
              or else Nkind (N) in N_Attribute_Reference
                                 | N_Identifier
                                 | N_Type_Conversion
              or else (Nkind (N) = N_Op_Minus
                        and then Nkind (Right_Opnd (N)) = N_Real_Literal);
         end Stop_Searching_Original_Node;

         --  Local variables

         Nod : Node_Id := Expr;

      --  Start of processing for Output_Original_Expression

      begin
         pragma Assert (Mode in Check_Orig_Expr | Output_Orig_Expr);

         --  Handle constant-folded named numbers

         if Nkind (Nod) = N_Real_Literal
           and then Present (Original_Entity (Nod))
         then
            Nod := Expression (Parent (Original_Entity (Nod)));
         end if;

         --  Traverse back the chain of original nodes until we find a node
         --  that must be processed to generate the original expression.

         while Has_Original_Node (Nod)
           and then not Stop_Searching_Original_Node (Nod)
         loop
            Nod := Original_Node (Nod);
         end loop;

         --  Process the node (which may require recursion)

         Success := True;

         if Comes_From_Source (Nod)
           and then Nkind (Nod) = N_Real_Literal
         then
            Write_Real_Number_Col_Check (Nod, Success, Mode);

         elsif Nkind (Nod) = N_Op_Minus
           and then Nkind (Right_Opnd (Nod)) = N_Real_Literal
         then
            Output_Open_Parenthesis (Nod);

            if Mode /= Check_Orig_Expr then
               Write_Char ('-');
            end if;

            Output_Original_Expression (Right_Opnd (Nod), Success, Mode);
            Output_Close_Parenthesis (Nod);

         elsif Nkind (Nod) in N_Binary_Op then
            declare
               Left_Success    : Boolean;
               Operand_Success : Boolean := True;
               Right_Success   : Boolean := True;

            begin
               Output_Open_Parenthesis (Nod);
               Output_Original_Expression
                 (Left_Opnd (Nod), Left_Success, Mode);

               if Left_Success then
                  case Nkind (Nod) is
                     when N_Op_Add =>
                        if Mode /= Check_Orig_Expr then
                           Write_Str (" + ");
                        end if;

                     when N_Op_Subtract =>
                        if Mode /= Check_Orig_Expr then
                           Write_Str (" - ");
                        end if;

                     when N_Op_Multiply =>
                        if Mode /= Check_Orig_Expr then
                           Write_Str (" * ");
                        end if;

                     when N_Op_Divide =>
                        if Mode /= Check_Orig_Expr then
                           Write_Str (" / ");
                        end if;

                     when others =>
                        if Mode = Check_Orig_Expr then
                           Operand_Success := False;
                        else
                           pragma Assert (False);
                           raise Program_Error;
                        end if;
                  end case;

                  if Operand_Success then
                     Output_Original_Expression
                       (Right_Opnd (Nod), Right_Success, Mode);
                  end if;
               end if;

               Output_Close_Parenthesis (Nod);

               Success :=
                 Left_Success and Operand_Success and Right_Success;
            end;

         --  For type conversions we continue iterating trying to locate
         --  the ultimate original expression.

         elsif Nkind (Nod) = N_Type_Conversion then
            declare
               Typ     : constant Entity_Id := Entity (Subtype_Mark (Nod));
               Src_Typ : constant Entity_Id :=
                           Get_Full_View (Etype (Expression (Nod)));
            begin
               --  Do not generate the original expression when it requires
               --  conversions from other types (i.e. integer or fixed-point
               --  types).

               if not Is_Floating_Point_Type (Typ)
                 or else not Is_Floating_Point_Type (Src_Typ)
               then
                  Success := False;

               else
                  if Mode /= Check_Orig_Expr then
                     Write_Str ("((");
                     Cprint_Type_Name (Typ);
                     Write_Char (')');
                  end if;

                  Output_Original_Expression
                    (Expression (Nod), Success, Mode);

                  if Mode /= Check_Orig_Expr then
                     Write_Char (')');
                  end if;
               end if;
            end;

         elsif Nkind (Nod) = N_Identifier then
            declare
               Decl : constant Node_Id := Parent (Entity (Nod));

            begin
               if Nkind (Decl) = N_Object_Renaming_Declaration then
                  Output_Original_Expression
                    (Name (Decl), Success, Mode);

               elsif Nkind (Expression (Decl)) = N_Real_Literal then
                  Output_Original_Expression
                    (Expression (Decl), Success, Mode);
               else
                  --  The identifier may reference another constant that is
                  --  initialized by means of an expression. We do not support
                  --  such cases.

                  Success := False;
               end if;
            end;

         --  Ada attributes are obviously not directly supported by C

         elsif Nkind (Nod) = N_Attribute_Reference then
            Success := False;

         --  Cannot output the original real number

         else
            Success := False;
         end if;
      end Output_Original_Expression;

      ---------------------------------
      -- Write_Real_Number_Col_Check --
      ---------------------------------

      procedure Write_Real_Number_Col_Check
        (Node    : Node_Id;
         Success : out Boolean;
         Mode    : T_Mode)
      is
         U     : constant Ureal     := Realval (Node);
         U_Typ : constant Entity_Id := Etype (Node);

         procedure Append_Suffix;
         --  Append the suffix associated with the literal to ensure that its
         --  computation is performed by C with the right arithmetic: no
         --  suffix defines in C a literal of a double, 'F' defines a literal
         --  of a float number, and 'L' defines a literal of a long double.

         function Is_Big_Number (Number : Uint) return Boolean;
         --  Return True if abs (Number) is larger or equal to 2**128

         procedure UI_Write (Input : Uint; Format : UI_Format := Auto);
         --  Writes a representation of Uint, consisting of a possible minus
         --  sign, followed by the value to the output file. The form of the
         --  value is an integer literal in either decimal (no base) or
         --  hexadecimal (base 16) format as appropriate. UI_Format shows which
         --  format to use. Auto, the default, asks UI_Write to make a guess at
         --  which output format will be more convenient to read.

         procedure Write (Real : Ureal);
         --  Writes value of Real to standard output. As a result of evaluation
         --  of static expressions, it is possible to generate constants (e.g.
         --  1/13) which have no such representation.

         -------------------
         -- Append_Suffix --
         -------------------

         procedure Append_Suffix is
            Typ : constant Entity_Id := Matching_Standard_Type (U_Typ);

         begin
            pragma Assert (Mode /= Check_Orig_Expr);

            if Typ = Standard_Short_Float or else Typ = Standard_Float then
               Write_Char ('F');

            elsif Typ = Standard_Long_Float then
               null;

            elsif U_Typ = Standard_Long_Long_Float then
               Write_Char ('L');
            end if;
         end Append_Suffix;

         -------------------
         -- Is_Big_Number --
         -------------------

         function Is_Big_Number (Number : Uint) return Boolean is
         begin
            return abs Number >= Uint_2 ** Uint_128;
         end Is_Big_Number;

         --------------
         -- UI_Write --
         --------------

         procedure UI_Write (Input : Uint; Format : UI_Format := Auto) is
         begin
            pragma Assert (Mode /= Check_Orig_Expr);

            --  For large numbers the routine Uintp.UI_Write outputs all its
            --  digits, which may result in a number too long for C.

            pragma Assert (not Is_Big_Number (Input));
            Write_Str (UI_Image (Input, Format));
         end UI_Write;

         -----------
         -- Write --
         -----------

         procedure Write (Real : Ureal) is
            T : Uint;

         begin
            Success := True;

            --  If value is negative, we precede the constant by a minus sign

            if UR_Is_Negative (Real) and then Mode /= Check_Orig_Expr then
               Write_Char ('-');
            end if;

            --  Zero is zero

            if UR_Is_Zero (Real) then
               if Mode /= Check_Orig_Expr then
                  Write_Str ("0.0");
                  Append_Suffix;
               end if;

            --  For constants with a denominator of zero, the value is simply
            --  the numerator value, since we are dividing by base**0, which
            --  is 1.

            elsif Denominator (Real) = 0 then
               if Mode /= Check_Orig_Expr then
                  UI_Write (Numerator (Real), Decimal);
                  Write_Str (".0");
                  Append_Suffix;
               end if;

            --  Small powers of 2 get written in decimal fixed-point format

            elsif Rbase (Real) = 2
              and then Denominator (Real) >= 1
              and then Denominator (Real) <= 3
            then
               if Mode /= Check_Orig_Expr then
                  if Denominator (Real) = 1 then
                     T := Numerator (Real) * (10 / 2);
                     UI_Write (T / 10, Decimal);
                     Write_Char ('.');
                     UI_Write (T mod 10, Decimal);

                  elsif Denominator (Real) = 2 then
                     T := Numerator (Real) * (100 / 4);
                     UI_Write (T / 100, Decimal);
                     Write_Char ('.');
                     UI_Write (T mod 100 / 10, Decimal);

                     if T mod 10 /= 0 then
                        UI_Write (T mod 10, Decimal);
                     end if;

                  elsif Denominator (Real) = 3 then
                     T := Numerator (Real) * (1000 / 8);
                     UI_Write (T / 1000, Decimal);
                     Write_Char ('.');
                     UI_Write (T mod 1000 / 100, Decimal);

                     if T mod 100 /= 0 then
                        UI_Write (T mod 100 / 10, Decimal);

                        if T mod 10 /= 0 then
                           UI_Write (T mod 10, Decimal);
                        end if;
                     end if;
                  end if;

                  Append_Suffix;
               end if;

            --  Constants in base 10 can be written in normal Ada literal style

            elsif Rbase (Real) = 10 then

               if Mode = Check_Orig_Expr then

                  --  Cannot output large numbers

                  if Is_Big_Number (Numerator (Real)) then
                     Success := False;
                     return;
                  end if;

               else

                  --  Use fixed-point format for small scaling values

                  if Denominator (Real) < 0
                    and then Denominator (Real) > -3
                  then
                     UI_Write
                       (Numerator (Real) * Rbase (Real)**(-Denominator (Real)),
                        Decimal);
                     Write_Str (".0");

                  elsif Denominator (Real) = 1 then
                     UI_Write (Numerator (Real) / 10, Decimal);
                     Write_Char ('.');
                     UI_Write (Numerator (Real) mod 10, Decimal);

                  elsif Denominator (Real) = 2 then
                     UI_Write (Numerator (Real) / 100, Decimal);
                     Write_Char ('.');
                     UI_Write (Numerator (Real) / 10 mod 10, Decimal);
                     UI_Write (Numerator (Real) mod 10, Decimal);

                  --  Else use decimal exponential format

                  else
                     pragma Assert (not Is_Big_Number (Numerator (Real)));

                     --  Write decimal constants with a nonzero unit digit.
                     --  This matches usual scientific notation.

                     UI_Image (Numerator (Real), Decimal);
                     Write_Char (UI_Image_Buffer (1));
                     Write_Char ('.');

                     if UI_Image_Length = 1 then
                        Write_Char ('0');
                     else
                        Write_Str (UI_Image_Buffer (2 .. UI_Image_Length));
                     end if;

                     Write_Char ('E');
                     UI_Write
                       (Int (UI_Image_Length - 1) - Denominator (Real),
                        Decimal);
                  end if;

                  Append_Suffix;
               end if;

            --  For numbers with nonzero base we should output the expression
            --  numerator/base**exponent. However this is not feasible for the
            --  general case because C90 does not have a builtin exponentiation
            --  operator. Therefore we handle the number as follows:

            --    * For regular numbers we normalize the real number and
            --      output the resulting rational number (numerator /
            --      denominator).

            --    * For large numbers we rely on the C pow() function and
            --      output the number numerator/pow(base,exponent). This
            --      approach cannot be used with numbers that are part of
            --      a constant expression since it is rejected by the C
            --      compiler.

            elsif Rbase (Real) /= 0 then
               if Mode = Check_Orig_Expr then
                  Success := False;
                  return;
               end if;

               declare
                  Norm_Real : Ureal;

               begin
                  --  Note that we do not propagate the negative sign to the
                  --  normalized number since the minus character was already
                  --  sent to the output.

                  Norm_Real :=
                    UR_From_Components
                      (Num      => Norm_Num (Real),
                       Den      => Norm_Den (Real),
                       Negative => False);

                  if not Is_Big_Number (Numerator (Norm_Real))
                    and then not Is_Big_Number (Denominator (Norm_Real))
                  then
                     Write (Norm_Real);
                  else
                     Error_Msg_N ("number too large", Node);
                  end if;
               end;

            --  Rationals where numerator is divisible by denominator can be
            --  output as literals after we do the division. This includes the
            --  common case where the denominator is 1.

            elsif Numerator (Real) mod Denominator (Real) = 0 then
               if Mode /= Check_Orig_Expr then
                  UI_Write (Numerator (Real) / Denominator (Real), Decimal);
                  Write_Str (".0");
                  Append_Suffix;
               end if;

            --  Other non-based (rational) constants are written in num/den
            --  style

            else
               Success := False;

               if Mode /= Check_Orig_Expr then
                  UI_Write (Numerator (Real), Decimal);
                  Write_Str (".0");
                  Append_Suffix;

                  Write_Char ('/');

                  UI_Write (Denominator (Real), Decimal);
                  Write_Str (".0");
                  Append_Suffix;
               end if;
            end if;
         end Write;

         --  Local variables

         D : constant Uint := Denominator (U);
         N : constant Uint := Numerator (U);

      --  Start of processing for Write_Real_Number_Col_Check

      begin
         if Mode /= Check_Orig_Expr then
            Col_Check
              (UI_Decimal_Digits_Hi (D) + UI_Decimal_Digits_Hi (N) + 4);
         end if;

         Write (U);
      end Write_Real_Number_Col_Check;

      --  Local variables

      Success : Boolean;

   --  Start of processing for Write_Ureal_Col_Check

   begin
      --  In order to improve the readability of the generated code check if
      --  we can output in C the original Ada expression associated with this
      --  real number.

      Output_Original_Expression (Node, Success, Mode => Check_Orig_Expr);

      --  If we can successfully generate the original expression the we repeat
      --  the same tree traversal to generate such output.

      if Success then
         Output_Original_Expression (Node, Success, Mode => Output_Orig_Expr);

      --  Otherwise output this number (which may imply generating it as a
      --  rational number).

      else
         Write_Real_Number_Col_Check (Node, Success, Mode => Output_Number);
      end if;
   end Write_Ureal_Col_Check;

end Cprint;
