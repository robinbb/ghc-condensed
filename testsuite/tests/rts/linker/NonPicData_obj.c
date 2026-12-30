/* Loaded by NonPicData.c. optopt is a variable of the C library that neither
 * the rts nor base uses. */
#include <unistd.h>

#if defined(READ)
int use(void) { return optopt; }
#elif defined(WRITE)
int use(void) { optopt = 7; return 0; }
#elif defined(FUNCTION)
/* The address of a function, taken as an operand like a variable's. */
int use(void)
{
    pid_t (*address)(void);
    __asm__("leaq getppid(%%rip), %0" : "=r"(address));
    return address() == getppid();
}
#endif
