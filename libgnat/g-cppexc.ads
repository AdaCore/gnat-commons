------------------------------------------------------------------------------
--                                                                          --
--                         GNAT RUN-TIME COMPONENTS                         --
--                                                                          --
--                  G N A T . C P P _ E X C E P T I O N S                   --
--                                                                          --
--                                 S p e c                                  --
--                                                                          --
--                     Copyright (C) 2013-2026, AdaCore                     --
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

--  This package provides an interface for raising and handling C++ exceptions
--
------------------------
-- Raising Exceptions --
------------------------
--
--  One can raise C++ exceptions of builtin types, and of class types.
--
--  Given the following declarations:
--
--    Cpp_Int_Exception : exception;
--    pragma Import (Cpp, Cpp_Int_Exception, "_ZTIi");
--    -- _ZTIi is the std::type_info object for C++ type int.
--
--    procedure Raise_Int_Exception is
--      new GNAT.Cpp_Exceptions.Raise_Cpp_Exception (Integer);
--
--  This statement is equivalent to C++ "throw 42;":
--
--    Raise_Int_Exception (Cpp_Int_Exception'Identity, 42);
--
--
--  Given the declarations:
--
--    package E3_Class is
--      --  from C++:
--      --    struct E3 {
--      --      E3();
--      --      E3(const E3&);
--      --      virtual ~E3();
--      --      int c;
--      --    };
--      --    E3::E3() : c(42) {}
--      --    E3::E3(const E3&e3) : c(e3.c+1) {}
--      --    E3::~E3() {}
--      type E3 is tagged limited record
--        C : int;
--      end record
--      with Import => True, Convention => CPP;
--
--      function E3_Constructor return E3;
--      pragma Cpp_Constructor (E3_Constructor, "_ZN2E3C1Ev");
--      --  E3::E3()
--
--      function E3_Copy_Constructor (X : E3) return E3;
--      pragma Cpp_Constructor (E3_Copy_Constructor, "_ZN2E3C1ERKS_");
--      --  E3::E3(const E3&)
--
--      procedure E3_Destructor (Self : E3)
--      with Import => True,
--           Convention => CPP,
--           External_Name => "_ZN2E3D1Ev";
--      --  E3::~E3()
--    end E3_Class;
--    use E3_Class;
--
--    procedure Raise_E3 is new Gnat.Cpp_Exceptions.Raise_Exception
--      (E3, E3_Copy_Constructor, E3_Destructor);
--
--    Ex3 : exception
--    with Import => True,
--         Convention => CPP,
--         External_Name => "_ZTI2E3";
--    -- _ZTI2E3 is the std::type_info object for C++ struct E3.
--
--    R3 : E3 := E3_Constructor
--
--  The following block raises R3 as an Ex3 exception, and handles it.
--
--    begin
--
--      Raise_E3 (Ex3'Identity, R3);
--      --  Same as C++ throw E3();
--
--    exception
--      when others =>
--        R3.E3_Destructor;
--
--    end;
--
-------------------------------
-- Inspecting raised objects --
-------------------------------
--
--  While handling C++-style exceptions, the raised object can be
--  inspected.
--
--  Given the following Ada declarations:
--
--    Ex : exception;
--    pragma Import (Cpp, Ex, "_ZTI1x'Class");
--    _ZTI1x is the std::type_info object for C++ struct x.
--    'Class makes Ex a "class-wide" exception, so that types
--    derived from struct x are handled as Ex as well.
--
--    procedure ThrowEx;
--    pragma Import (Cpp, ThrowEx, "_Z2txv");
--    _Z2txv is the mangled name for C++ function tx().
--
--    Addr : System.Address;
--
--  And given the following C++ declarations and definitions:
--
--    struct x { /* ... */ };
--    struct y : x { /* ... */ };
--
--    bool some_cond(); // unspecified
--
--    void tx() {
--      if (some_cond ())
--        throw x{};
--      else
--        throw y{};
--    }
--
--  The following Ada block calls the exception-raising imported
--  function and handles the C++ exception.  One way the raised object
--  can be gotten to is by its address:
--
--    begin
--
--      ThrowEx;
--
--    exception
--      when Occx : Ex =>
--        --  C++ catch (struct x &thrown_x)
--
--        Addr := GNAT.CPP_Exception.Get_Object_Address (Occx);
--
--        --  Addr now holds the address of the x object raised by
--        --  ThrowEx, &thrown_x. If ThrowEx raises a derived type,
--        --  Addr will be the address of the x-typed subobject.
--
--        --  declare
--        --    Obj : X_Class; -- assume X_Class is defined elsewhere.
--        --    for Obj'Address use Addr;
--        --  begin
--        --    --  Do something with Obj.
--        --  end;
--
--    end;
--
--
--  Copies of raised objects of builtin types can be obtained
--  directly.  Given some of the above declarations, plus the
--  following:
--
--    function Get_Int_Object is
--      new GNAT.Cpp_Exceptions.Get_Object (Integer);
--
--    I : Integer;
--
--  This is how an exception handler can get to the raised integer:
--
--    begin
--
--      Raise_Int_Exception (Cpp_Int_Exception'Identity, 42);
--
--    exception
--
--      when Occi : Cpp_Int_Exception =>
--        --  C++ catch (int &thrown_i)
--
--        I := Get_Int_Object (Occi);
--
--        --  I now holds the value 42.
--
--    end;
--
--
--  Raised objects of builtin types can also be obtained by reference.
--  Given these additional declarations:
--
--    function Get_Int_Object_by_Reference is
--      new GNAT.Cpp_Exceptions.Get_Access_To_Object (Integer);
--
--    R : access Integer;
--
--  An exception handler can get a reference to the raised object as
--  follows:
--
--    begin
--
--      Raise_Int_Exception (Cpp_Int_Exception'Identity, 42);
--
--    exception
--
--      when Occi : Cpp_Int_Exception =>
--        --  C++ catch (int &thrown_i)
--
--        R := Get_Int_Object_by_Reference (Occi);
--
--        --  R.all now holds the value 42.
--
--    end;
--
--
--  The above does not work for C++ exceptions of class types, because
--  in Ada they're tagged types.  Given the above declaration of Ex3
--  and R3, plus the following:
--
--    function Get_E3_Object_by_Reference is
--      new GNAT.Cpp_Exceptions.Get_Access_To_Tagged_Object (E3);
--
--    RE3 : access E3;
--
--  The following block shows how to obtain an access to the raised
--  object:
--
--    begin
--
--      Raise_E3 (Ex3'Identity, R3);
--
--    exception
--
--      when OccE3 : Ex3 =>
--        --  C++ catch (E3 &thrown_E3)
--
--        RE3 := Get_E3_Object_by_Reference (OccE3);
--
--        --  RE3 now references the raised E3 object.
--
--    end;
--
---------------------------------
-- Inspecting Type Information --
---------------------------------
--
--  The C++ RTTI (Run-Time Type Information) std::type_info object
--  imported for the exception declaration can be obtained from the
--  exception identity.
--
--  The std::type_info object associated with the dynamic type of a
--  raised object can be obtained from the exception occurrence.
--
--  The dynamic type associated with the exception occurrence may
--  differ from the static type associated with a class-wide exception
--  type:
--
--    begin
--
--      Raise_E3 (Ex3'Identity, R3);
--
--    exception
--
--      when Occ : Ex3 =>
--
--        pragma Assert (Ex3'Identity = Exception_Identity (Occ));
--        --  The occurrence's Exception_Identity names the handler type.
--
--        pragma Assert (Get_Type_Info (Ex3'Identity)
--                       .Equals (Get_Type_Info (Occ)));
--        --  The occurrence's std::type_info might name a derived type.
--        --  But since we've raised an E3, that's what we've got.
--
--    end;

with System;
with Ada.Exceptions; use Ada.Exceptions;
with GNAT.CPP.Std; use GNAT.CPP.Std;

package GNAT.CPP_Exceptions is
   generic
      type T is private;
   procedure Raise_Cpp_Exception (Id : Exception_Id; Value : T);
   --  Raise a C++ exception identified by Id. Associate Value with this
   --  occurrence. Id must refer to an exception that has the Cpp convention.

   generic
      type T is limited private;
      with function Copy (Obj : T) return T;
      with procedure Destructor (Obj : T);
   procedure Raise_Exception (Id : Exception_Id; Value : T);
   --  Raise a C++ exception identified by Id. Associate Value with
   --  this occurrence. Id must refer to an exception that has the Cpp
   --  convention. Value may be of a limited type, so a Copy function
   --  must be provided; the expectation is that a copy-constructor
   --  will be named to initialize the object in the temporary storage
   --  allocated for the exception occurrence, and that a destructor
   --  will be named to deinitialize the object.

   function Get_Object_Address
     (X : Exception_Occurrence) return System.Address;
   --  Extract the address of the object associated with X. The
   --  exception of the occurrence X must have a Cpp Convention. When
   --  the exception handler catches a base type of the raised object,
   --  the returned address is that of the base type part of the
   --  object, the type explicitly expected by the handler.

   generic
      type T is private;
   function Get_Object (X : Exception_Occurrence) return T;
   --  Extract the object associated with X. The exception of the
   --  occurrence X must have a Cpp Convention. When the exception
   --  handler catches a base type of the raised object, the returned
   --  object would be (a copy of) the base type portion of the
   --  object. Since record types imported from C++ must be limited,
   --  this is only usable for primitive types.

   generic
      type T is limited private;
   function Get_Access_To_Object (X : Exception_Occurrence)
                                 return access T;
   --  Extract the object associated with X. The exception of the
   --  occurrence X must have a Cpp Convention. When the exception
   --  handler catches a base type of the raised object, access is
   --  returned to the base type part of the object, the type
   --  explicitly expected by the handler.

   generic
      type T is tagged limited private;
   function Get_Access_To_Tagged_Object (X : Exception_Occurrence)
                                        return access T'Class;
   --  Extract the object associated with X. The exception of the
   --  occurrence X must have a Cpp Convention. When the exception
   --  handler catches a base type of the raised object, access is
   --  returned to the base type part of the object, the type
   --  explicitly expected by the handler.

   function Get_Type_Info (X : Exception_Occurrence) return Type_Info_Ptr;
   --  Obtain the type information of the full C++ object raised as X.
   --  When the exception is caught using a base-type match exception,
   --  this may be a derived class from that named for the exception.

   function Get_Type_Info (Id : Exception_Id) return Type_Info_Ptr;
   --  Obtain the type information of a C++ exception type. This will
   --  be the std::type_info object named in the exception
   --  declaration, even if ID is taken from an exception occurrence
   --  containing an object of a derived type.

end GNAT.CPP_Exceptions;
