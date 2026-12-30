/* With +RTS -xp the linker loads an object anywhere in the address space, all
 * its sections together. Its code must be executable, its data writable, and
 * no memory both. */
#include "Rts.h"

#include <stdio.h>
#include <string.h>

/* The protection of the page that holds an address, such as "r-x". */
static const char *protection(void *address)
{
    static char result[4];
    char line[4096];
    unsigned long start, end;
    FILE *maps = fopen("/proc/self/maps", "r");
    if (maps == NULL) barf("no /proc/self/maps");
    strcpy(result, "???");
    while (fgets(line, sizeof line, maps)) {
        char prot[8];
        if (sscanf(line, "%lx-%lx %7s", &start, &end, prot) == 3
            && start <= (unsigned long)address
            && (unsigned long)address < end) {
            memcpy(result, prot, 3);
        }
    }
    fclose(maps);
    return result;
}

static void *lookup(const char *name)
{
    void *address = lookupSymbol((char *)name);
    if (address == NULL) barf("no %s", name);
    return address;
}

int main(int argc, char *argv[])
{
    int fini_calls = 0;
    RtsConfig config = defaultRtsConfig;
    config.rts_opts_enabled = RtsOptsAll;
    config.rts_opts = "-xp";
    hs_init_ghc(&argc, &argv, config);
    initLinker_(0);

    char *path = argv[1];
    bool archive = strstr(path, ".a") != NULL;
    if (!(archive ? loadArchive(path) : loadObj(path))) barf("not loaded");
    int (*use)(void) = lookup("use");
    int *data = lookup("data");
    int *zeros = lookup("zeros");
    if (!resolveObjs()) barf("not resolved");

    printf("%s:\n", path);
    printf("  code %s", protection((void *)use));
    printf(", data %s", protection(data));
    printf(", bss %s", protection(zeros));
    printf(", alignment %lu\n", (unsigned long)zeros % 64);
    printf("  after the initialisers: %d %d\n", *data, *zeros);
    printf("  use returned %d\n", use());
    printf("  after use: %d %d\n", *data, *zeros);
    fflush(stdout);

    if (!archive) {
        *(int **)lookup("fini_calls") = &fini_calls;
        unloadObj(path);
        performMajorGC();
        printf("  %d finaliser ran\n", fini_calls);
    }
    hs_exit();
    return 0;
}
