/* An object compiled without -fPIC reaches the C library's symbols only within
 * 2 GB. For a function that is farther away the linker supplies a jump island;
 * for a variable it must refuse the object, since the island would be read as
 * data, or written. */
#define _GNU_SOURCE
#include "Rts.h"

#include <dlfcn.h>
#include <stdio.h>
#include <stdlib.h>

int main(int argc, char *argv[])
{
    hs_init(&argc, &argv);
    initLinker_(0);

    /* This program must not name optopt itself: the system linker would then
     * give it a copy of the variable, within reach of the object. */
    int *variable = dlsym(RTLD_DEFAULT, "optopt");
    if (variable == NULL) barf("no optopt");
    *variable = 42;

    printf("%s: ", argv[1]);
    if (!loadObj(argv[1]) || !resolveObjs()) {
        printf("refused\n");
        return 0;
    }
    int (*use)(void) = lookupSymbol("use");
    if (use == NULL) barf("no use");
    printf("%s, ", llabs((char *)use - (char *)variable) > 0x7fffffffLL
                       ? "far" : "NEAR, so this proves nothing");
    fflush(stdout);
    int result = use();
    printf("returned %d, optopt is %d\n", result, *variable);
    return 0;
}
