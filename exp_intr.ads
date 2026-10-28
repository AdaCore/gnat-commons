------------------------------------------------------------------------------
--                                                                          --
--                         GNAT COMPILER COMPONENTS                         --
--                                                                          --
--                             E X P _ I N T R                              --
--                                                                          --
--                                 S p e c                                  --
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

--  Processing for expanding intrinsic subprogram calls

with Namet; use Namet;
with Types; use Types;

package Exp_Intr is

   procedure Add_Source_Info
     (Buf : in out Bounded_String;
      Loc : Source_Ptr;
      Nam : Name_Id);
   --  Append a string to Buf depending on Nam, which is the name of one of the
   --  intrinsics declared in GNAT.Source_Info; see g-souinf.ads for
   --  documentation of these intrinsics. Loc is passed to provide location
   --  information where it is needed.

   procedure Expand_Source_Info (N : Node_Id; Nam : Name_Id);
   --  Rewrite the node as the appropriate string literal or positive constant.
   --  Nam is the name of one of the intrinsics declared in GNAT.Source_Info;
   --  see g-souinf.ads for documentation of these intrinsics.

   procedure Expand_Intrinsic_Call (N : Node_Id; E : Entity_Id);
   --  N is a function call node or procedure call statement node whose
   --  corresponding subprogram is intrinsic (i.e. was the subject of an
   --  Import or Interface pragma specifying the subprogram as intrinsic).
   --  The effect is to replace the call with appropriate specialized nodes.
   --  The second argument is the entity for the subprogram spec.

   procedure Expand_Intrinsic_Logical_Operator (N : Node_Id);
   --  Expand an intrinsic "and", "or" or "xor" operator, converting the
   --  operands and result through an unsigned type when needed.

   procedure Expand_Intrinsic_Operator (N : Node_Id);
   --  Rewrite an intrinsic arithmetic operator as the corresponding predefined
   --  operator, converting its operands and result to expose numeric types.

   procedure Expand_Intrinsic_Unary_Operator (N : Node_Id);
   --  Ditto, for arithmetic unary operators

end Exp_Intr;
