#include <termios.h>

int
main (void)
{
  struct termios t;

  cfsetispeed (&t, B0);
  cfsetospeed (&t, B0);
}
