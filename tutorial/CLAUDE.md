# Writing the tutorial

`README.md` (sections "Pages", "Examples" and "Conventions") is the
authoring guide, and `DESIGN.md` the decisions behind it. Rules:

- Every program on a page is an example with both expected verdicts, and
  is checked: run `tutorial/check` on the examples that you add or change,
  and do not hand in a page whose examples do not pass with ghc-condensed.
  The GHC verdicts stay unchecked until the reference compiler is built.
- State only what a check or the fork's records support. The records are
  `DELETED-EXTENSIONS.md`, `DELETED-WARNINGS.md` and the removal commits'
  messages; a claim about the fork's behaviour that none of them states is
  checked with an example or with the compiler before it is written.
- Never copy a compiler's message into the prose; the build shows the
  captured one under the example.
- Wrap prose at 76 columns, never inside a code span or a link's URL.
- Run `tutorial/build` and read the changed pages before calling a page
  done.
