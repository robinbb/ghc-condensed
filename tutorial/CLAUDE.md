# Writing the tutorial

`README.md` (sections "Pages", "Examples" and "Conventions") is the
authoring guide, and `DESIGN.md` the decisions behind it. Rules:

- Every program on a page is an example, and is checked: run
  `tutorial/check` on the examples that you add or change, and do not hand
  in a page whose examples do not pass. A `before` variant is the program
  as GHC accepts it and carries both verdicts (`ghc=ok`); every other
  variant is code for ghc-condensed and carries its verdict alone
  (`README.md`, "Examples" and "Conventions").
- The fork's compiler is built from this branch's merge base with `master`,
  by `tutorial/compiler`, never from the tip of `master`, and never borrowed
  from another checkout. After a rebase, run `tutorial/compiler`,
  `tutorial/tools` and `tutorial/check` again (`README.md`, "Building").
- Every section ends with "Staging with GHC": the GHC options that
  approximate its change, checked by a `ghc-staged` verdict on its
  examples, and where GHC still differs. Find GHC's real verdict and
  code with `check`; never assume that they match the fork's. A written
  flag page lists its options in its `staging` field.
- State only what a check or the fork's records support. The records are
  `DELETED-EXTENSIONS.md`, `DELETED-WARNINGS.md` and the removal commits'
  messages; a claim about the fork's behaviour that none of them states is
  checked with an example or with the compiler before it is written.
- Never copy a compiler's message into the prose; the build shows the
  captured one under the example.
- Wrap prose at 76 columns, never inside a code span or a link's URL.
- Run `tutorial/build` and read the changed pages before calling a page
  done.
