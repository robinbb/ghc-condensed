/* Several threads call initLinker_ at once, as GHC API sessions in one
 * process do. When the call returns, in whichever thread, the linker must be
 * ready: each thread looks up an RTS symbol that only the linker's own table
 * knows. A thread that returned early used the table before it existed. */
#include "Rts.h"

#include <pthread.h>
#include <stdio.h>

#define THREADS 8

static pthread_barrier_t barrier;
static int found[THREADS];

static void *start(void *arg)
{
    int *result = arg;
    pthread_barrier_wait(&barrier);
    initLinker_(0);
    *result = lookupSymbol("newCAF") != NULL;
    return NULL;
}

int main(int argc, char *argv[])
{
    pthread_t threads[THREADS];
    int ready = 0;

    hs_init(&argc, &argv);
    pthread_barrier_init(&barrier, NULL, THREADS);
    for (int i = 0; i < THREADS; i++) {
        if (pthread_create(&threads[i], NULL, start, &found[i]) != 0) {
            barf("pthread_create failed");
        }
    }
    for (int i = 0; i < THREADS; i++) {
        pthread_join(threads[i], NULL);
        ready += found[i];
    }
    printf("%d of %d threads found the linker ready\n", ready, THREADS);
    hs_exit();
    return 0;
}
