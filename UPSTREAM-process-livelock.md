# Upstream fix: a large environment livelocks `createProcess`

This fork fixed the hang of shake's command test in its own copy of the
`process` library (2026-12-22). This note records what fixing it upstream
would take, in `process`, in GHC's runtime, and for the reports to shake
and cabal-install, since the defect is not the fork's: the reproducer below
hangs the same way when built with GHC 9.14.1.

## The defect

Four facts combine, each measured on 2026-12-22:

1. `process` passes a child's environment and arguments through
   `withMany withFilePath` and `withMany withCString`
   (`System/Process/Posix.hs`, `withCEnvironment` and
   `createProcess_Internal`), which nest one allocation bracket per string,
   so the stack used grows linearly with the number of variables or
   arguments.
2. `createProcess` reaches that code masked when its caller is masked, as
   shake's `cmd` is.
3. A program with a small stack limit then overflows it: shake's test
   suite links `-with-rtsopts=-K1K`, and its `env` test, which passes the
   whole environment through `AddEnv`, overflowed at 322 variables.
4. GHC's runtime defers a stack overflow in a masked thread: it queues the
   `StackOverflow` exception as a message to the thread itself
   (`throwToSelf` in `threadStackOverflow`, `rts/Threads.c`; Note [Throw to
   self when masked] in `rts/RaiseAsync.c`) and returns without growing the
   stack. The scheduler reruns the thread, which overflows at the same
   point and queues another message, without end: no child process, memory
   growing until the process is killed. An unmasked overflow is raised as
   usual.

The reproducer, 400 variables under a 1 KB stack, livelocks with GHC
9.14.1 and with this fork's compiler, and finishes at once with 300
variables or without `mask_`:

```haskell
module Main (main) where

import Control.Exception (mask_)
import System.Environment (getArgs)
import System.Process (createProcess, proc, env, waitForProcess)

main :: IO ()
main = do
  [n] <- map read <$> getArgs
  let vars = [("V" ++ show i, "x") | i <- [1 .. n :: Int]]
  (_, _, _, h) <- mask_ $ createProcess (proc "true" []) { env = Just vars }
  r <- waitForProcess h
  print (n, r)
```

```
ghc -O -threaded -rtsopts -with-rtsopts=-K1K -package process Masked.hs
./Masked 300    # prints (300,ExitSuccess)
./Masked 400    # never returns
```

## 1. process (github.com/haskell/process)

- **Change.** In `System/Process/Posix.hs`, allocate the strings in a
  loop into one null-terminated array, freed in a `finally`, in place of
  the nested brackets: the fork's `withCStringArray0` and `freeBelow`
  (`libraries/process/System/Process/Posix.hs`), used by
  `withCEnvironment` and for the argument array of
  `createProcess_Internal`.
  - Strings are allocated with `newFilePath` (the filesystem encoding,
    as `withFilePath` used) and `newCString` (the locale encoding, as
    `withCString` used), so nothing changes in what the child receives.
  - The loop runs masked and frees the strings already allocated if an
    allocation fails.
- **Upstream's style.** The fork's copy differs from upstream's only in
  its import lists: the fork has no implicit Prelude, so it imports
  `length` and `Ord((>=))` explicitly. Upstream's patch changes the two
  function bodies and needs no import beyond what the module has.
- **Other platforms.**
  - `System/Process/JavaScript.hs` has the same `withMany withCString`
    shape for the environment. Whether the JavaScript backend's stack
    limit makes it matter is not measured; the same loop would serve.
  - `System/Process/Windows.hsc` builds the environment as one string
    and is not affected.
- **Test.** process's own test suite runs with `-N` and the default stack
  limit, so it cannot see the defect as it stands.
  - Upstream needs either an executable linked with
    `-with-rtsopts=-K1K` that the test suite runs and checks, as
    `cli-child` is run now, or a test in GHC's testsuite.
  - The fork's test is the second kind: `ProcessLargeEnvMasked` in
    `testsuite/tests/process`. It passes 2,000 variables and 2,000
    arguments masked under `-K1K` and checks that the child sees the last
    variable and the argument count. It hangs without the fix and passes
    with it.
- **Release.**
  - A changelog entry.
  - A process release.
  - The process submodule bumped in GHC, with the test added to
    `testsuite/tests/process/all.T` there.

## 2. GHC's runtime (gitlab.haskell.org/ghc/ghc)

The library fix removes this trigger only. Any masked code that needs
more stack than `-K` allows still livelocks: a deep `foldr` inside a
`bracket`'s acquire step, for one. That is the deeper defect, for a GHC
issue with the reproducer above, citing #767 and #8303, which introduced
the deferral.

- **What the Note intends.** The overflow is delivered when the thread
  unmasks. The thread cannot reach the unmask point, since it gets no
  more stack, so the deferral never ends.
- **Possible fixes, for the issue to decide:**
  - When deferring the exception, grow the stack by a chunk, so that the
    masked computation can run to its unmask point, where the queued
    `StackOverflow` is raised. `-K` then becomes a soft limit inside a
    mask. A hard cap beyond it, a multiple of `-K` or a new flag, would
    end a runaway masked computation with a fatal "stack overflow in
    masked code" error, not unbounded memory.
  - At the least, stop queueing a fresh `MessageThrowTo` on every rerun
    and report a fatal error, which turns the livelock into a diagnosed
    failure.
- **Tests.** An `rts` test for each outcome. A masked computation that
  overflows `-K1K` and then unmasks must terminate with `StackOverflow`
  at the unmask, or with the fatal error, under a test timeout.
- **Measure.** The effect of a growing stack on programs that rely on
  `-K` to bound memory, and whether the GHC testsuite's existing
  stack-overflow tests (`rts/T9579`, `concurrent/should_run/conc012`)
  still pass.

## 3. shake (github.com/ndmitchell/shake)

Nothing in shake is wrong: its test suite's `-K1K` exposed the defect. A
report would tell its maintainers that the `command` test hangs whenever
the test environment has more than about 320 variables, with the current
`process` (1.6.30.0) on any GHC, and point to the `process` fix. No change
to shake is needed once that is released.

## 4. cabal-install (github.com/haskell/cabal)

Not a defect, but the reason a test environment can be that large.
`cabal test` gives the test process a `<package>_datadir` variable for
every local package of the project. The corpus's tier-1 project gave
shake's test 162 more variables than a project of shake's dependency
closure alone, which crossed the threshold.

The hang started when the corpus moved from cabal-install 3.16.1.0 to
3.18.2.0 (2026-12-19), so 3.18 may export more of these variables than 3.16
did. That is not verified: 3.16 cannot solve the corpus's project, whose
`ghc-paths` Setup needs a newer Cabal. A report should measure first,
since exporting only the data directories of the test's own dependencies
would also keep large projects well clear of such limits.

## Status in this fork

- Done (2026-12-22): the `process` change and the `ProcessLargeEnvMasked`
  test.
- Not done: the reports and patches above. The runtime behaviour is
  unchanged here; that is a decision for upstream, or for this fork
  separately.
