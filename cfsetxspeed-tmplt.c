/****************************************************************************
 *                                                                          *
 *                         GNAT COMPILER COMPONENTS                         *
 *                                                                          *
 *                          C F S E T X S P E E D                           *
 *                                                                          *
 *                          C Implementation File                           *
 *                                                                          *
 *            Copyright (C) 2026, Free Software Foundation, Inc.            *
 *                                                                          *
 * GNAT is free software;  you can  redistribute it  and/or modify it under *
 * terms of the  GNU General Public License as published  by the Free Soft- *
 * ware  Foundation;  either version 3,  or (at your option) any later ver- *
 * sion.  GNAT is distributed in the hope that it will be useful, but WITH- *
 * OUT ANY WARRANTY;  without even the  implied warranty of MERCHANTABILITY *
 * or FITNESS FOR A PARTICULAR PURPOSE.                                     *
 *                                                                          *
 * As a special exception under Section 7 of GPL version 3, you are granted *
 * additional permissions described in the GCC Runtime Library Exception,   *
 * version 3.1, as published by the Free Software Foundation.               *
 *                                                                          *
 * You should have received a copy of the GNU General Public License and    *
 * a copy of the GCC Runtime Library Exception along with this program;     *
 * see the files COPYING3 and COPYING.RUNTIME respectively.  If not, see    *
 * <http://www.gnu.org/licenses/>.                                          *
 *                                                                          *
 * GNAT was originally developed  by the GNAT team at  New York University. *
 * Extensive contributions were provided by Ada Core Technologies Inc.      *
 *                                                                          *
 ****************************************************************************/


#include <termios.h>

#define VERSIONING_PLACEHOLDER

#if defined (VERSIONED)

extern int __gnat_pinned_cfsetispeed (struct termios *termios_p,
                                      speed_t speed);
__asm__ (".symver __gnat_pinned_cfsetispeed, cfsetispeed@SYMBOL_VERSION");

int
__gnat_cfsetispeed (struct termios *termios_p, speed_t speed)
{
  return __gnat_pinned_cfsetispeed (termios_p, speed);
}

extern int __gnat_pinned_cfsetospeed (struct termios *termios_p,
                                      speed_t speed);
__asm__ (".symver __gnat_pinned_cfsetospeed, cfsetospeed@SYMBOL_VERSION");

int
__gnat_cfsetospeed (struct termios *termios_p, speed_t speed)
{
  return __gnat_pinned_cfsetospeed (termios_p, speed);
}

#elif defined (UNVERSIONED)

int
__gnat_cfsetispeed (struct termios *termios_p, speed_t speed)
{
  return cfsetispeed (termios_p, speed);
}

int
__gnat_cfsetospeed (struct termios *termios_p, speed_t speed)
{
  return cfsetospeed (termios_p, speed);
}

#else

#error "Attempting to compile uninstantiated template."

#endif
