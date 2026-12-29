/* The linker must run the .init section of an object it loads, and the .fini
 * section when it unloads the object, though neither is a function: see Note
 * [.init and .fini sections are fragments] in rts/linker/InitFini.c. */
#include "Rts.h"

#include <stdio.h>

int main(int argc, char *argv[])
{
    int fini_calls = 0;

    hs_init(&argc, &argv);
    initLinker_(0);
    if (!loadObj("InitFragment_obj.o") || !resolveObjs()) {
        barf("InitFragment_obj.o does not load");
    }
    int *calls = lookupSymbol("init_calls");
    int *aligned = lookupSymbol("init_aligned");
    int **fini = lookupSymbol("fini_calls");
    if (!calls || !aligned || !fini) {
        barf("a symbol of InitFragment_obj.o is missing");
    }
    printf("init: %d calls, %d with an aligned stack\n", *calls, *aligned);
    fflush(stdout);

    *fini = &fini_calls;
    unloadObj("InitFragment_obj.o");
    performMajorGC();
    printf("fini: %d call\n", fini_calls);
    hs_exit();
    return 0;
}
