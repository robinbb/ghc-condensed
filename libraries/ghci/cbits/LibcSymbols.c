/* Note [The C library of a static interpreter]
 * ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
 * Interpreted code that calls a C function must reach the C library that the
 * interpreter itself runs on. A dynamically linked interpreter asks dlsym. A
 * fully static one, linked against musl, has no dlsym, so the rts linker used
 * to find the function where any other library's are: in libc.a, of which it
 * then loaded a second copy. No start-up code had run for that copy, so its
 * malloc crashed and its getenv found no variable.
 *
 * This file has a table of every global symbol of libc.a. GHCi.ObjLink gives it
 * to the rts linker through ghciUseLibcSymbols, before initLinker, so nothing
 * is ever loaded from libc.a:
 *
 * - The list is LibcSymbols.h, which Hadrian writes from the libc.a of the
 *   C compiler in use (genLibcSymbols in hadrian/src/Rules/Generate.hs). Each
 *   line is SYM(number, name, REQUIRED or OPTIONAL, CODE or DATA).
 *
 * - A REQUIRED symbol is an ordinary reference, so it brings its member of
 *   libc.a into the program, and with it the members which that one needs. The
 *   library is therefore complete, and musl's weak default definitions
 *   (__fork_handler, __stdio_exit) are overridden as they should be. It costs
 *   0.4 MB in a program that contains the interpreter, and no other program
 *   links this file.
 *
 * - An OPTIONAL symbol is hidden: the shared libc.so does not export it, and
 *   a program linked to that one could not refer to it. The reference is weak,
 *   and initLinker passes over a symbol without an address. In a static
 *   program the REQUIRED symbols bring in every hidden one.
 *
 * - The symbols are STRENGTH_STRONG, because the loader does still scan
 *   libc.a, whose definitions must not replace these (Note [Strong symbols]).
 *
 * - The declarations go through asm names, since the compiler knows the types
 *   of malloc and others and would object to these.
 *
 * It is compiled under the cabal flag static-libc-symbols alone, which
 * Hadrian's fully_static flavour transformer sets when the target is musl.
 *
 * It does not define rtsExtraSyms (Note [Extra RTS symbols] in
 * rts/RtsSymbols.c), since that belongs to the program: an iserv with symbols
 * of its own defines it (test T25155), and needs the C library no less.
 */

#include "Rts.h"
#include "RtsSymbols.h"

#define REQUIRED /**/
#define OPTIONAL __attribute__((weak))

#define SYM(n, name, need, ty) extern char libc_sym_##n[] __asm__(name) need;
#include "LibcSymbols.h"
#undef SYM

static RtsSymbolVal libc_syms[] = {
#define SYM(n, name, need, ty) \
    { name, libc_sym_##n, STRENGTH_STRONG, SYM_TYPE_##ty },
#include "LibcSymbols.h"
#undef SYM
    { 0, 0, STRENGTH_NORMAL, SYM_TYPE_CODE } /* sentinel */
};

void ghciUseLibcSymbols(void);
void ghciUseLibcSymbols(void)
{
    RELAXED_STORE(&rtsLibcSyms, libc_syms);
}
