/* Loaded by AlwaysPic.c: an object with a section of every kind that the
 * linker places, among them a .init fragment. */
#include <unistd.h>

int data = 1;                                 /* .data */
int zeros[3] __attribute__((aligned(64)));    /* .bss, after a small one */
char small_zeros[8];
static const int table[4] = { 10, 20, 30, 40 };  /* .rodata */
int *fini_calls = 0;

__attribute__((used, noinline)) static void at_init(void) { data += 1; }
__asm__(".pushsection .init,\"ax\",@progbits\n"
        "\tcall at_init\n"
        ".popsection\n");

__attribute__((constructor)) static void construct(void) { zeros[0] = 5; }
__attribute__((destructor)) static void destruct(void)
{
    if (fini_calls) (*fini_calls)++;
}

int use(void)
{
    data += 100;
    zeros[0] += 100;
    small_zeros[data & 7] = 1;
    /* a function of the C library, which is far away */
    return table[data & 3] + (getppid() == getppid());
}
