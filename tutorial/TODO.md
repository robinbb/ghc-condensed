# Tutorial to-do

The gaps that the test port of 2026-12-23 found (hscolour 1.25 and
language-c 0.10.2) are all fixed, and so are those that the test port of
2026-12-26 found (polyparse 1.13.1 and lens-family-core 2.1.3). One gap
is known, from the rebase of 2026-12-28:

1. **Library changes: files are opened close-on-exec.** Since 41fe62a84c,
   `openFile` and its relatives in base and file-io, `hDuplicate` and
   `hDuplicateTo` set the flag, except on descriptors 0, 1 and 2. A program
   that passes a descriptor to a child process by its number compiles
   unchanged and then fails at run time; it clears the flag with unix's
   `setFdOption`. The chapter does not mention it.

The next test port, by an agent that has only the built tutorial and
packages from outside the corpus, is the way to find more.
