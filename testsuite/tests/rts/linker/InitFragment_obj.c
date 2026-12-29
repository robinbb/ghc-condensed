/* Loaded by InitFragment.c. Its .init and .fini sections are what an object
 * may put there: calls, with no function around them and no return. */
#include <stdint.h>

int init_calls = 0;       /* how many of the two calls in .init ran */
int init_aligned = 0;     /* ... with the stack the ABI promises */
int *fini_calls = 0;      /* the program's counter: this object is unloaded */

__attribute__((used, noinline)) static void at_init(void)
{
    init_calls++;
    init_aligned += (uintptr_t)__builtin_frame_address(0) % 16 == 0;
}

__attribute__((used, noinline)) static void at_fini(void)
{
    if (fini_calls) (*fini_calls)++;
}

__asm__(".pushsection .init,\"ax\",@progbits\n"
        "\tcall at_init\n"
        "\tcall at_init\n"
        ".popsection\n"
        ".pushsection .fini,\"ax\",@progbits\n"
        "\tcall at_fini\n"
        ".popsection\n");
