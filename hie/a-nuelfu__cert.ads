------------------------------------------------------------------------------
--                                                                          --
--                         GNAT RUNTIME COMPONENTS                          --
--                                                                          --
--     A D A . N U M E R I C S . E L E M E N T A R Y _ F U N C T I O N S    --
--                                                                          --
--                                 S p e c                                  --
--                                                                          --
--          Copyright (C) 1992-2025, Free Software Foundation, Inc.         --
--                                                                          --
-- GNAT is free software;  you can  redistribute it  and/or modify it under --
-- terms of the  GNU General Public License as published  by the Free Soft- --
-- ware  Foundation;  either version 3,  or (at your option) any later ver- --
-- sion.  GNAT is distributed in the hope that it will be useful, but WITH- --
-- OUT ANY WARRANTY;  without even the  implied warranty of MERCHANTABILITY --
-- or FITNESS FOR A PARTICULAR PURPOSE.                                     --
--                                                                          --
-- As a special exception under Section 7 of GPL version 3, you are granted --
-- additional permissions described in the GCC Runtime Library Exception,   --
-- version 3.1, as published by the Free Software Foundation.               --
--                                                                          --
-- You should have received a copy of the GNU General Public License and    --
-- a copy of the GCC Runtime Library Exception along with this program;     --
-- see the files COPYING3 and COPYING.RUNTIME respectively.  If not, see    --
-- <http://www.gnu.org/licenses/>.                                          --
--                                                                          --
-- GNAT was originally developed  by the GNAT team at  New York University. --
-- Extensive contributions were provided by Ada Core Technologies Inc.      --
--                                                                          --
------------------------------------------------------------------------------

--  This is the Cert specific version of a-ngelfu.adb

--  The separate version is necessary, because this system does not provide an
--  implementation of tanh, among other hyperbolic functions.

--  The run time currently has no code to implement this function, so the only
--  short term option was to remove the hyperbolic functions.

with System.Generic_C_Math_Interface;
with Ada.Numerics.Aux_Float;

package Ada.Numerics.Elementary_Functions is
   new System.Generic_C_Math_Interface
      (Float_Type => Float,
       C_Sqrt     => Ada.Numerics.Aux_Float.Sqrt,
       C_Log      => Ada.Numerics.Aux_Float.Log,
       C_Exp      => Ada.Numerics.Aux_Float.Exp,
       C_Pow      => Ada.Numerics.Aux_Float.Pow,

       C_Sin      => Ada.Numerics.Aux_Float.Sin,
       C_Cos      => Ada.Numerics.Aux_Float.Cos,
       C_Tan      => Ada.Numerics.Aux_Float.Tan,

       C_Asin     => Ada.Numerics.Aux_Float.Asin,
       C_Acos     => Ada.Numerics.Aux_Float.Acos,
       C_Atan2    => Ada.Numerics.Aux_Float.Atan2);
pragma Pure (Elementary_Functions);
