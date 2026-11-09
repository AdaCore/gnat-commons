------------------------------------------------------------------------------
--                                                                          --
--                         GNAT COMPILER COMPONENTS                         --
--                                                                          --
--                           S L O C _ U T I L S                            --
--                                                                          --
--                                 B o d y                                  --
--                                                                          --
--          Copyright (C) 1992-2026, Free Software Foundation, Inc.         --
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

with Atree;       use Atree;
with Sinfo.Nodes; use Sinfo.Nodes;
with Sinput;      use Sinput;
with Stringt;     use Stringt;

package body Sloc_Utils is

   function Paren_Required (N : Node_Id) return Boolean;
   --  Return True if parentheses around N are required by the syntax of its
   --  parent, for example in a qualified expression.

   --------------------------
   -- First_And_Last_Nodes --
   --------------------------

   procedure First_And_Last_Nodes
     (C                     : Node_Id;
      First_Node, Last_Node : out Node_Id)
   is
      Orig     : constant Node_Id           := Original_Node (C);
      Loc      : constant Source_Ptr        := Sloc (Orig);
      Sfile    : constant Source_File_Index := Get_Source_File_Index (Loc);
      Earliest : Node_Id;
      Latest   : Node_Id;
      Eloc     : Source_Ptr;
      Lloc     : Source_Ptr;

      function Test_First_And_Last (N : Node_Id) return Traverse_Result;
      --  Function applied to every node in the construct

      procedure Search_Tree_First_And_Last is new
        Traverse_Proc (Test_First_And_Last);
      --  Create traversal procedure

      -------------------------
      -- Test_First_And_Last --
      -------------------------

      function Test_First_And_Last (N : Node_Id) return Traverse_Result is
         Norig : constant Node_Id    := Original_Node (N);
         Loc   : constant Source_Ptr := Sloc (Norig);

      begin
         --  ??? For assignments that require accessiblity checks, e.g.:
         --
         --    Y := Func (123);
         --
         --  the function call gets an extra actual parameter association with
         --  Sloc of the assigned name "Y":
         --
         --    Y := Func (123, A8b => 2);
         --
         --  We can simply ignore those extra actual parameters when
         --  determining the Sloc range of the "Func (123)" expression.

         if Nkind (N) = N_Parameter_Association
           and then Is_Accessibility_Actual (N)
         then
            return Skip;
         end if;

         --  Check for earlier

         if Loc < Eloc

           --  Ignore nodes with no useful location information

           and then Loc /= Standard_Location
           and then Loc /= No_Location

           --  Ignore nodes from a different file. This ensures against cases
           --  of strange foreign code somehow being present. We don't want
           --  wild placement of messages if that happens.

           and then Get_Source_File_Index (Loc) = Sfile
         then
            Earliest := Norig;
            Eloc     := Loc;
         end if;

         --  Check for later

         if Loc > Lloc

           --  Ignore nodes with no useful location information

           and then Loc /= Standard_Location
           and then Loc /= No_Location

           --  Ignore nodes from a different file. This ensures against cases
           --  of strange foreign code somehow being present. We don't want
           --  wild placement of messages if that happens.

           and then Get_Source_File_Index (Loc) = Sfile
         then
            Latest := Norig;
            Lloc   := Loc;
         end if;

         return OK_Orig;
      end Test_First_And_Last;

   --  Start of processing for First_And_Last_Nodes

   begin
      if Nkind (Orig) in N_Subexpr
                       | N_Declaration
                       | N_Access_To_Subprogram_Definition
                       | N_Generic_Instantiation
                       | N_Component_Association
                       | N_Iterated_Component_Association
                       | N_Later_Decl_Item
                       | N_Use_Package_Clause
                       | N_Array_Type_Definition
                       | N_Renaming_Declaration
                       | N_Generic_Renaming_Declaration
                       | N_Assignment_Statement
                       | N_Raise_Statement
                       | N_Simple_Return_Statement
                       | N_Exit_Statement
                       | N_Pragma
                       | N_Use_Type_Clause
                       | N_With_Clause
                       | N_Attribute_Definition_Clause
                       | N_Subtype_Indication
      then
         Earliest := Orig;
         Eloc := Loc;
         Latest := Orig;
         Lloc := Loc;
         Search_Tree_First_And_Last (Orig);
         First_Node := Earliest;
         Last_Node := Latest;

      else
         First_Node := Orig;
         Last_Node := Orig;
      end if;
   end First_And_Last_Nodes;

   ----------------
   -- First_Node --
   ----------------

   function First_Node (C : Node_Id) return Node_Id is
      Fst, Lst : Node_Id;
   begin
      First_And_Last_Nodes (C, Fst, Lst);
      return Fst;
   end First_Node;

   ----------------
   -- First_Sloc --
   ----------------

   function First_Sloc (N : Node_Id) return Source_Ptr is
      SI  : constant Source_File_Index := Get_Source_File_Index (Sloc (N));
      SF  : constant Source_Ptr        := Source_First (SI);
      SL  : constant Source_Ptr        := Source_Last (SI);
      Src : constant Source_Buffer_Ptr := Source_Text (SI);
      F   : Node_Id;
      S   : Source_Ptr;

   begin
      F := First_Node (N);
      S := Sloc (F);

      if S not in SF .. SL then
         return S;
      end if;

      --  The following circuit is a bit subtle. When we have parenthesized
      --  expressions, then the Sloc will not record the location of the paren,
      --  but we would like to post the flag on the paren. So what we do is to
      --  crawl up the tree from the First_Node, adjusting the Sloc value for
      --  any parentheses we know are present. Yes, we know this circuit is not
      --  100% reliable (e.g. because we don't record all possible paren level
      --  values), but this is only for an error message so it is good enough.

      Node_Loop : loop
         --  Include parentheses around the top node, except when they are
         --  required by the syntax of the parent node.

         exit Node_Loop when F = N
           and then Paren_Required (N);

         Paren_Loop : for J in 1 .. Paren_Count (F) loop

            --  We don't look more than 12 characters behind the current
            --  location, and in any case not past the front of the source.

            Search_Loop : for K in 1 .. 12 loop
               exit Search_Loop when S = SF;

               if Src (S - 1) = '(' then
                  S := S - 1;
                  exit Search_Loop;

               elsif Src (S - 1) <= ' ' then
                  S := S - 1;

               else
                  exit Search_Loop;
               end if;
            end loop Search_Loop;
         end loop Paren_Loop;

         exit Node_Loop when F = N;
         F := Parent (F);
         exit Node_Loop when Nkind (F) not in N_Subexpr;
      end loop Node_Loop;

      return S;
   end First_Sloc;

   ---------------
   -- Last_Node --
   ---------------

   function Last_Node (C : Node_Id) return Node_Id is
      Fst, Lst : Node_Id;
   begin
      First_And_Last_Nodes (C, Fst, Lst);
      return Lst;
   end Last_Node;

   ---------------
   -- Last_Sloc --
   ---------------

   function Last_Sloc (N : Node_Id) return Source_Ptr is
      procedure Skip_Char (S : in out Source_Ptr);
      --  Skip one character of the source buffer at location S

      ---------------
      -- Skip_Char --
      ---------------

      procedure Skip_Char (S : in out Source_Ptr) is
      begin
         S := S + 1;
      end Skip_Char;

      --  Local variables

      SI  : constant Source_File_Index := Get_Source_File_Index (Sloc (N));
      SF  : constant Source_Ptr        := Source_First (SI);
      SL  : constant Source_Ptr        := Source_Last (SI);
      Src : constant Source_Buffer_Ptr := Source_Text (SI);
      F   : Node_Id;
      S   : Source_Ptr;

   --  Start of processing for Last_Sloc

   begin
      F := Last_Node (N);
      S := Sloc (F);

      if S not in SF .. SL then
         return S;
      end if;

      --  For string and character literals simply forward the sloc by their
      --  length including the closing quotes. Perhaps we should do something
      --  special for multibyte characters, but this code is only used to emit
      --  error messages, so it is not worth the effort.

      case Nkind (F) is
         when N_String_Literal =>
            return S + Source_Ptr (String_Length (Strval (F))) + 1;

         when N_Character_Literal =>
            return S + 2;

         --  Skip past integer literals, both decimal and based, integer and
         --  real. We can't greedily accept all allowed character, because
         --  we would consme too many of them in expressions like "123+ABC"
         --  or "123..456", so we follow quite precisely the Ada grammar and
         --  consume different characters depending on the context.

         when N_Integer_Literal =>

            --  Skip past the initial numeral, which either leads the decimal
            --  literal or is the base of a based literal.

            while S < SL
              and then Src (S + 1) in '0' .. '9' | '_'
            loop
               Skip_Char (S);
            end loop;

            --  Skip past #based_numeral#, if present

            if S < SL
              and then Src (S + 1) = '#'
            then
               Skip_Char (S);

               while S < SL
                 and then
                   Src (S + 1) in '0' .. '9' | 'a' .. 'f' | 'A' .. 'F' | '_'
               loop
                  Skip_Char (S);
               end loop;

               if S < SL
                 and then Src (S + 1) = '#'
               then
                  Skip_Char (S);
               end if;
            end if;

            --  Skip past exponent, if present

            if S < SL
              and then Src (S + 1) in 'e' | 'E'
            then
               Skip_Char (S);

               --  For positive exponents the plus sign is optional, but we
               --  can simply skip past both plus and minus.

               if S < SL
                 and then Src (S + 1) in '+' | '-'
               then
                  Skip_Char (S);
               end if;

               --  Skip past the numeral part

               while S < SL
                 and then Src (S + 1) in '0' .. '9' | '_'
               loop
                  Skip_Char (S);
               end loop;
            end if;

         when N_Real_Literal =>
            --  Skip past the initial numeral, which either leads the decimal
            --  literal or is the base of a based literal.

            while S < SL
              and then Src (S + 1) in '0' .. '9' | '_'
            loop
               Skip_Char (S);
            end loop;

            if S < SL then

               --  Skip the dot and continue with a decimal literal

               if Src (S + 1) = '.' then
                  Skip_Char (S);

                  while S < SL
                    and then Src (S + 1) in '0' .. '9' | '_'
                  loop
                     Skip_Char (S);
                  end loop;

               --  Skip the hash and continue with a based literal

               elsif Src (S + 1) = '#' then
                  Skip_Char (S);

                  while S < SL
                    and then
                      Src (S + 1) in '0' .. '9' | 'a' .. 'f' | 'A' .. 'F' | '_'
                  loop
                     Skip_Char (S);
                  end loop;

                  if S < SL
                    and then Src (S + 1) = '.'
                  then
                     Skip_Char (S);
                  end if;

                  while S < SL
                    and then
                      Src (S + 1) in '0' .. '9' | 'a' .. 'f' | 'A' .. 'F' | '_'
                  loop
                     Skip_Char (S);
                  end loop;

                  if S < SL
                    and then Src (S + 1) = '#'
                  then
                     Skip_Char (S);
                  end if;
               end if;
            end if;

            --  Skip past exponent, if present

            if S < SL
              and then Src (S + 1) in 'e' | 'E'
            then
               Skip_Char (S);
               --  For positive exponents the plus sign is optional, but we
               --  can simply skip past both plus and minus.

               if Src (S + 1) in '+' | '-' then
                  Skip_Char (S);
               end if;

               --  Skip past the numeral part

               while S < SL
                 and then Src (S + 1) in '0' .. '9' | '_'
               loop
                  Skip_Char (S);
               end loop;
            end if;

         --  For other nodes simply skip past a keyword/identifier

         when others =>
            while S in SF .. SL - 1
              and then Src (S + 1)
                in
              '0' .. '9' | 'a' .. 'z' | 'A' .. 'Z' | '_'
            loop
               Skip_Char (S);
            end loop;
      end case;

      --  The following circuit attempts at crawling up the tree from the
      --  Last_Node, adjusting the Sloc value for any parentheses we know
      --  are present, similarly to what is done in First_Sloc.

      Node_Loop : loop
         --  Include parentheses around the top node, except when they are
         --  required by the syntax of the parent node.

         exit Node_Loop when F = N
           and then Paren_Required (N);

         Paren_Loop : for J in 1 .. Paren_Count (F) loop

            --  We don't look more than 12 characters after the current
            --  location

            Search_Loop : for K in 1 .. 12 loop
               exit Node_Loop when S = SL;

               if Src (S + 1) = ')' then
                  S := S + 1;
                  exit Search_Loop;

               elsif Src (S + 1) <= ' ' then
                  S := S + 1;

               else
                  exit Search_Loop;
               end if;
            end loop Search_Loop;
         end loop Paren_Loop;

         exit Node_Loop when F = N;
         F := Parent (F);
         exit Node_Loop when Nkind (F) not in N_Subexpr;
      end loop Node_Loop;

      --  Remove any trailing space

      while S in SF + 1 .. SL
        and then Src (S) = ' '
      loop
         S := S - 1;
      end loop;

      return S;
   end Last_Sloc;

   --------------------
   -- Paren_Required --
   --------------------

   function Paren_Required (N : Node_Id) return Boolean is
   begin
      --  In a qualifed_expression the expression part needs to be enclosed in
      --  parentheses.

      if Nkind (Parent (N)) = N_Qualified_Expression then
         return N = Expression (Parent (N));

      else
         return False;
      end if;
   end Paren_Required;

end Sloc_Utils;
