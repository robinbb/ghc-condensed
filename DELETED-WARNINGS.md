# Deleted warning flags

**64 warning flags deleted.**

Beside the language extensions
([DELETED-EXTENSIONS.md](DELETED-EXTENSIONS.md)) this fork deletes warning
flags: the flag disappears from the compiler in every spelling (`-W`,
`-Wno-`, `-Werror=`, `-Wwarn=` and `-Wno-error=`, all unrecognised
afterwards; the `-fwarn-` and `-fno-warn-` spellings of every flag went on
2026-12-13, with `-Wnot`), its diagnostic is hard-coded or deleted, and
the tree, the testsuite and the external package corpus are made clean in
the same commit, whose message is the detailed record of what the removal
touched. The entries below are in the order of their deletion. For each
flag it gives:

- **Deleted**: the date of the removal.
- **Now**: what the diagnostic is without the flag: an error with no flag,
  which stops the module under `-w` and `-Wwarn` too, or a warning no flag
  controls where an error would not fail the build, or gone, when the
  diagnostic is deleted with the flag.
- **Codes**: the diagnostic codes the flag controlled, with their
  constructors, and what became of each; a code retired with the flag is
  marked `Outdated` in `GHC.Types.Error.Codes`.
- **Groups**: the warning groups that enabled the flag before its deletion,
  from `GHC.Driver.Flags` at the fork point, commit 3d326d7d28: `-Wdefault`
  (on with no flag), `-W` (which `-Wextra` and `-Wall` include), `-Wall` or
  `-Wunused-binds` (a group whose last member, `-Wunused-top-binds`, went
  on 2026-12-13, and the group with it).
- **Files**: the files the removal commit edits, by area, the corpus apart.
- **Lines**: lines added and deleted by the removal commit, and the net
  change, counted over the whole repository except `hadrian/`,
  `external-packages/` and this file. A positive net change is explained in
  a few words.
- **Notes**: in at most three lines, what a later edit has to live with: the
  cases never reported, the tools that find or fix the sites, the traps met.

`-Wdodgy-imports`

- Deleted: 2026-11-30.
- Now: Error, no flag.
- Codes: `TcRnDodgyImports`: GHC-99623 (a `T(..)` item with nothing to bring
  along: a synonym, an abstract type, an associated type, a class without
  methods), GHC-61689 (a `hiding` clause naming what the module does not
  export) and GHC-10237 (a child the hidden parent lacks), errors with the
  warning's messages.
- Groups: `-W`.
- Files: compiler 7, nofib 3, testsuite 51, docs 2, CLAUDE.md; corpus 34.
- Lines: +133 −131, net +2 (the flag's tests became `compile_fail`, with
  expectations).
- Notes: Haskell 2010 already made the hiding case an error (report 5.3.1).
  `dodgy-corpus.rb` in `baselines/dodgy-imports-2026-11-30/` finds sites
  without a build, from import lists against `--show-iface` exports.

`-Woperator-whitespace-ext-conflict`

- Deleted: 2026-12-01.
- Now: Error, no flag.
- Codes: GHC-47082, `PsErrOperatorWhitespaceExtConflict` (the warning's
  constructor, renamed): a prefix `$` or `$$` without TemplateHaskell, a
  prefix `%` without LinearTypes or Modifiers and, new with the removal, a
  prefix `.` (`(.f)`) or tight infix `.` (`f.g`) without
  OverloadedRecordDot. The lexer still returns the operator token, so every
  site of a module is reported at once.
- Groups: `-Wdefault`.
- Files: compiler 25, libraries 17, utils 1, `ghc/` 1, nofib 46, testsuite
  43, docs 2; corpus 260.
- Lines: +408 −348, net +60 (OpWsDot and NumericUnderscoresFail1b are new
  tests).
- Notes: `-Woperator-whitespace` still exempts `.`. The dependency scan
  lexes the first token after the imports, so a conflict there is a module's
  only error. `lexdots` under `baselines/` finds the sites without a build.

`-Wunrecognised-warning-flags`

- Deleted: 2026-12-01.
- Now: Error, no flag.
- Codes: GHC-93741, `DriverUnrecognisedFlag`: a `-W...` flag the compiler
  does not know, on the command line, in a cabal file's `ghc-options` or in
  an `OPTIONS_GHC` pragma, stops the compilation; a `-Wx-...` category name
  is always recognised.
- Groups: `-Wdefault`.
- Files: compiler 6, libraries 5, testsuite 7, docs 1, CLAUDE.md; corpus 67.
- Lines: +48 −63, net −15.
- Notes: Every deleted flag's spellings now stop a build that still passes
  them: the strip's `REMOVED_WARNINGS` lists them all, and the corpus
  wrapper (`lib/ghcwrap.rb`) drops one from a module alex or happy wrote.

`-Wunused-imports`

- Deleted: 2026-11-30.
- Now: Error, no flag; the SOURCE-import case a warning no flag controls.
- Codes: `TcRnUnusedImport`: GHC-66111 (a whole import) and GHC-38856
  (listed names), errors. GHC-88907, `DriverUnnecessarySourceImports` (a
  `{-# SOURCE #-}` import no cycle needs), shared the flag and is a warning
  no flag controls, since only `--make` logs it. GHC-52986,
  `DodgyImportsWildcard`, retired: a wildcard matching nothing is this error
  now.
- Groups: `-W`.
- Files: compiler 15, libraries 409, utils 227, `ghc/` 1, nofib 168,
  testsuite 1,449, docs 1, linters 4, `prelude-imports/` 4, Hadrian 4,
  `build-warnings/` 1, `.gitattributes` and CLAUDE.md; corpus 3,011.
- Lines: +6,005 −7,158, net −1,153 (850 of the added lines are the
  `prelude-imports/` tools, 1,797 the rn011 and rn012 expectations).
- Notes: `import M ()` and `import Prelude hiding (..)` are never reported.
  `prelude-imports/unused.rb` trims the sites a build log reports; Hadrian
  and the corpus wrapper fix up generated modules.

`-Wunused-foralls`

- Deleted: 2026-12-12.
- Now: Error, no flag.
- Codes: GHC-54180, `TcRnUnusedQuantifiedTypeVar`: a type variable bound by
  an explicit `forall` (a signature, a nested or an existential `forall`, a
  kind signature, a rule's type binders; a visible `forall a ->` too) that
  the rest of the type does not mention. A declaration head's binders stay
  exempt, since dropping one changes the kind.
- Groups: `-W`.
- Files: compiler 5, libraries 1, utils 2, testsuite 162, docs 2,
  CLAUDE.md; corpus 14.
- Lines: +847 −1092, net −245.
- Notes: Delete the binder (`tools/rewrite-uf.rb`), or use it: `k ->
  t` for a kind's `forall (a :: k) -> t`, a `Proxy a` argument for a term's
  required one. A kind signature cannot declare an invisible phantom
  parameter; the head's `@a` does.

`-Wunused-local-binds`

- Deleted: 2026-12-04.
- Now: Error, no flag.
- Codes: GHC-40910, `TcRnUnusedName` with the `UnusedNameLocalBind`
  provenance (the code stays live for the others): a let- or where-bound
  function or variable, or a variable of a local pattern binding, that
  nothing uses. A name beginning with an underscore is never reported; the
  GHCi prompt counts a statement's binders as used (`tcUserStmt`).
- Groups: `-W`, `-Wunused-binds` (which now means the top-level and pattern
  flags).
- Files: compiler 6, libraries 8, utils 2, nofib 70, testsuite 227, docs 1,
  Hadrian 1, CLAUDE.md; corpus 80.
- Lines: +805 −1,058, net −253.
- Notes: Use is transitive from the body: `_x = f y` leaves `y` reported and
  `!_ = e` keeps nothing in `e` alive. A test's dead subject takes an
  underscore, as the renamer error preempts the typechecker's.

`-Winaccessible-code`

- Deleted: 2026-12-05.
- Now: Error, no flag.
- Codes: GHC-40564, `TcRnInaccessibleCode` (a pattern match whose
  constructor brings a contradiction into scope) and GHC-28129,
  `TcRnInaccessibleCoAxBranch` (an equation of a closed type family that
  earlier equations overlap), errors with the warning's messages. Derived
  instances stay exempt through a local-environment bit in place of the
  flag.
- Groups: `-Wdefault`.
- Files: compiler 11, testsuite 41, docs 1, CLAUDE.md; corpus 1.
- Lines: +230 −303, net −73.
- Notes: `-fdefer-type-errors` does not defer it (a given error outside the
  deferral path) and `considerAccessible` does not silence it. A pmcheck
  test about such a branch loses its point to the typechecker.

`-Woverlapping-patterns`

- Deleted: 2026-12-05.
- Now: Error, no flag.
- Codes: GHC-53633, `DsOverlappingPatterns` (a clause that earlier clauses
  make unreachable) and GHC-94210, `DsInaccessibleRhs` (a right-hand side
  the checker proves inaccessible), errors with the warning's messages. The
  checker now runs on every module; record updates and derived code stay
  exempt.
- Groups: `-Wdefault`.
- Files: compiler 10, libraries 3, utils 5, nofib 5, testsuite 241, docs 1,
  CLAUDE.md; corpus 22.
- Lines: +1,483 −1,393, net +90 (99 compile_fail expectations gain the
  warnings their modules always had, a driver change).
- Notes: Correct a flagged match; never guard it with `considerAccessible`.
  The checker sees literal scrutinees and bound values, a function result is
  opaque. A failing module reports its warnings now, a driver change.

`-Wunused-pattern-binds`

- Deleted: 2026-12-05.
- Now: Error, no flag.
- Codes: GHC-61367, `TcRnUnusedPatternBinds` (a pattern binding that binds
  no variable), an error with the warning's message. A lone `_`, a bang, a
  splice, and any pattern but `~p` under `Strict` are exempt.
- Groups: `-W` (`-Wextra`), `-Wunused-binds`.
- Files: compiler 5, testsuite 31, docs 1, CLAUDE.md; corpus 3.
- Lines: +149 −156, net −7.
- Notes: Bang a binding kept as an assertion; delete one that was a no-op.
  The `Strict` exemption is the fork's: the desugarer bangs the binding
  after the renamer reports it. The renamer error hides typechecker ones.

`-Wincomplete-patterns`

- Deleted: 2026-12-06.
- Now: Error, no flag.
- Codes: GHC-62161, `DsNonExhaustivePatterns`, an error with the warning's
  message in the contexts the flag covered: the equations of a function, the
  alternatives of a `case`, `\case`, `\cases` or multi-way if, and the
  guards of a pattern binding. The same code stayed a warning under
  `-Wincomplete-uni-patterns` (deleted 2026-12-07) and
  `-Wincomplete-record-updates` (deleted 2026-12-09), and is an error in
  every context now.
- Groups: `-W` (`-Wextra`).
- Files: compiler 8, libraries 16, utils 11, hadrian 1, nofib 184, testsuite
  559, docs 5, CLAUDE.md; corpus 108.
- Lines: +3,576 −1,551, net +2,025 (a catch-all equation or alternative per
  site: 559 testsuite and 184 nofib files).
- Notes: A catch-all after a bare variable pattern is a redundant match,
  itself an error. happy's `$$` token cases are strict bindings (hadrian,
  the corpus happy-lib copies). A warm Hadrian root hides library sites.

`-Wincomplete-uni-patterns`

- Deleted: 2026-12-07.
- Now: Error, no flag.
- Codes: GHC-62161, `DsNonExhaustivePatterns`, an error with the warning's
  message in the contexts the flag covered: a lambda, a pattern binding and
  a lazy pattern. The same code stayed a warning under
  `-Wincomplete-record-updates` until its deletion on 2026-12-09.
- Groups: `-Wall`.
- Files: compiler 45, libraries 29, utils 10, hadrian 2, nofib 61, testsuite
  98, docs 3, CLAUDE.md; corpus 342.
- Lines: +2,209 −1,816, net +393 (a `case` with an error alternative per
  pattern binding, a `\case` with a catch-all per lambda; arity combinators
  in the two primop modules).
- Notes: `!(x, ())` keeps a strict binding's one binder lazy; `error` is
  levity-polymorphic where `panic` is not (the lexer). happy's `$$` token
  cases end with `_ -> notHappyAtAll` (hadrian, the corpus happy-lib
  copies).

`-Wdodgy-exports`

- Deleted: 2026-12-08.
- Now: Error, no flag.
- Codes: `TcRnDodgyExports`: GHC-75356 (`DodgyExportsEmptyParent`, a
  `T(..)` item with nothing to bring along: a synonym, a type or data
  family, a class without methods, a type imported abstractly), GHC-64649
  (`DodgyExportsNullModule`, a `module M` item that exports nothing; a
  signature file's is exempt, being a requirement the merge fills) and
  GHC-09224 (`DodgyExportsWildcard`, a `type ..` or `data ..` wildcard
  matching nothing), errors with the warning's messages.
- Groups: `-W`.
- Files: compiler 6, libraries 1, nofib 2, testsuite 46, utils 5, docs 1,
  `build-warnings/` 1, CLAUDE.md; corpus 546 (one commit with
  `-Wduplicate-exports`).
- Lines: +447 −313, net +134 (183 of the added lines are
  `build-warnings/sweep.rb`; shared with `-Wduplicate-exports`).
- Notes: `T(..)` of a type imported abstractly is the common case. Found
  without a build from the dist's interface files
  (`external-packages/export-scan.rb`) and by `build-warnings/sweep.rb`.

`-Wduplicate-exports`

- Deleted: 2026-12-08.
- Now: Error, no flag.
- Codes: GHC-47854, `TcRnDuplicateExport` (an entity named explicitly in
  two items, or alone in one and covered by another), GHC-51876,
  `TcRnDupeModuleExport` (`module M` twice), GHC-34992,
  `TcRnDupeWildcardExport` (a namespace wildcard twice) and GHC-31584,
  `TcRnDuplicateNamedDefaultExport` (a named default twice), errors with
  the warning's messages.
- Groups: `-Wdefault`.
- Files: compiler 6, libraries 1, nofib 2, testsuite 46, utils 5, docs 1,
  `build-warnings/` 1, CLAUDE.md; corpus 546 (one commit with
  `-Wdodgy-exports`).
- Lines: +447 −313, net +134 (shared with `-Wdodgy-exports`).
- Notes: Two `module` items, `T(..)` beside `module M`, or a class beside
  its associated type still pass (`dupExport_ok`). A pragma or `-w` hides
  a site from the logs: `external-packages/typecheck.rb` forces the flags.

`-Wmissing-fields`

- Deleted: 2026-12-08.
- Now: Error, no flag.
- Codes: GHC-20125, `TcRnMissingFields` (a record construction that leaves a
  lazy field uninitialised, `C {..}` with a field not in scope, `C {}` of a
  constructor with fields), an error with the warning's message; a missing
  strict field was already GHC-95909.
- Groups: `-Wdefault`.
- Files: compiler 5, testsuite 24, docs 1, `build-warnings/` 1, CLAUDE.md;
  corpus 31.
- Lines: +133 −116, net +17.
- Notes: A field the program never forces is written out as `error`, what
  the thunk was (a `QuasiQuoter` with only `quoteExp`). A test of the
  missing field's bottom (`RecConError`) cannot be written here.

`-Wmissing-methods`

- Deleted: 2026-12-08.
- Now: Error, no flag.
- Codes: GHC-06201, `TcRnUnsatisfiedMinimalDef` (a method of the minimal
  complete definition left out) and GHC-08585, `AssocInstanceMissing` (an
  associated type without a default left out), errors with the warnings'
  messages; an instance whose context has an `Unsatisfiable` or a
  `TypeError` constraint is exempt, as is one in an hs-boot file or a
  signature.
- Groups: `-Wdefault`.
- Files: compiler 8, libraries 5, nofib 10, testsuite 178, docs 2, haddock
  fixtures 2, build-warnings 1, CLAUDE.md; corpus 28.
- Lines: +889 −893, net −4.
- Notes: A method the program never calls is written out as `error`, what
  the thunk was, and the binder must be visible (the import item names it).
  The runtime `NoMethodError` remains only through a loose `MINIMAL` pragma.

`-Wincomplete-record-selectors`

- Deleted: 2026-12-09.
- Now: Error, no flag.
- Codes: GHC-17335, `DsIncompleteRecordSelector` (a selector of a field that
  not every constructor has, applied where the pattern-match checker cannot
  rule the other constructors out, unsaturated, or reached through record
  dot) and GHC-86894, `TcRnHasFieldResolvedIncomplete` (a `HasField`
  constraint solved for such a field), errors with the warnings' messages; a
  use after a match, or at a GADT result type, that rules the other
  constructors out stays accepted.
- Groups: `-Wall`.
- Files: compiler 11, libraries 5, testsuite 16, docs 1, hadrian 1,
  build-warnings 1, CLAUDE.md; corpus 44.
- Lines: +359 −236, net +123 (ghc-heap's heap_all matches both closures per
  constructor; T24891a is a new test).
- Notes: An unsaturated selector is always reported. The fix is a match or
  the selector written out as a total function with an error alternative; a
  test of the selector's bottom cannot be written here.

`-Wincomplete-record-updates`

- Deleted: 2026-12-09.
- Now: Error, no flag.
- Codes: GHC-62161, `DsNonExhaustivePatterns` in the record-update context
  (the code of every non-exhaustive match), an error with the warning's
  message: an update of a field that not every constructor of its type has,
  where the checker cannot prove the record is one of the constructors with
  the field; an update after a match that rules the others out, or through
  a pattern synonym a `COMPLETE` pragma covers, stays accepted.
- Groups: `-Wall`.
- Files: compiler 21, libraries 9, testsuite 25, docs 3, utils 9, hadrian 1,
  CLAUDE.md; corpus 70.
- Lines: +366 −288, net +78 (the matches before the updates, the Var
  setters' panic equations, the users guide's accepted shapes).
- Notes: The fix is a match before the update (an as-pattern, a case on the
  other constructors, a `COMPLETE` pragma) or a constructor application; a
  runtime `PatternMatchFail` now needs a `COMPLETE` pragma that lies.

`-Wunused-matches`

- Deleted: 2026-12-11.
- Now: Error, no flag.
- Codes: GHC-40910, `TcRnUnusedName` with the `UnusedNameMatch`
  provenance (the code stays live for the top-level, imported and
  type-pattern ones): a variable bound by a term-level pattern, an
  invisible type pattern `@a` included, that the right-hand side does not
  use. A name beginning with an underscore is never reported; a bind at
  the GHCi prompt, a pattern quote, the fields a `{..}` binds and derived
  code are exempt.
- Groups: `-W`.
- Files: compiler 12, libraries 53, utils 8, nofib 297, testsuite 1,125,
  docs 1, Hadrian 2, CLAUDE.md; corpus 221.
- Lines: +8,099 −7,948, net +151 (the CLAUDE.md paragraphs, the
  derived-code exemption and the accepted expectations; the sites are
  one-for-one rewrites).
- Notes: A wildcard, or `_name` where an expectation names it; `x@p` loses
  its `x@`. happy names every binder it generates: Hadrian's
  `wildcardUnusedBinders` and the corpus happy-lib copies fix the shapes.

`-Wunbanged-strict-patterns`

- Deleted: 2026-12-12.
- Now: Gone. A local pattern binding that binds an unlifted variable without
  an outermost bang (`let I# y = x`) is accepted silently and matched
  strictly, as every such binding always was; nothing asks for the `!`.
- Codes: GHC-21030, `DsUnbangedStrictPatterns`, retired (`Outdated`).
- Groups: `-W`.
- Files: compiler 8, docs 3, testsuite 11, CLAUDE.md; corpus 1
  (`strip.rb`).
- Lines: +39 −189, net −150.
- Notes: `looksLazyPatBind` and Pat.hs's import of GHC.Hs.Binds went with
  the check; the unlifted clause of `ds_val_bind` is unchanged. A mandatory
  `~` on lazy pattern bindings was considered, not done.

`-Wunused-top-binds`

- Deleted: 2026-12-13.
- Now: Error, no flag.
- Codes: GHC-40910, `TcRnUnusedName` with the `UnusedNameTopDecl`
  provenance (the code stays live for the others): a top-level definition
  that is neither exported nor used, a function or variable, a type
  constructor or class, a data constructor, a record field or a class
  method. A name beginning with an underscore is never reported; a module
  without an export list is never affected; in an hs-boot file only a
  definition without a parent is reported. The `UnusedNameImported`
  provenance, which nothing produced, is gone.
- Groups: `-W`, `-Wunused-binds`, which it was the last member of: the
  group is gone too.
- Files: compiler 14, libraries 24, utils 17, testsuite 347, nofib 61,
  docs 1, hadrian 2, CLAUDE.md; corpus 160 (157 package files,
  `manifest.yaml`, `strip.rb`, `ghcwrap.rb`).
- Lines: +1450 −1785, net −335.
- Notes: Use is transitive from the exports, instance bodies, rules and
  annotations, never from an unreferenced `_x` (2026-12-23). A generated
  parser's dead template bindings are deleted after generation.

`-Whi-shadowing`

- Deleted: 2026-12-13.
- Now: Gone. The flag was deprecated at the fork point ("it is not used,
  and was never implemented"): no check ran under it, so nothing changes
  but the flag's recognition.
- Codes: none; the flag controlled no diagnostic.
- Groups: `-Wall`.
- Files: compiler 2, docs 1; corpus 1 (`strip.rb`).
- Lines: +0 −25, net −25.
- Notes: No file of the tree, the testsuite or the corpus named the flag.

`-Wredundant-record-wildcards`

- Deleted: 2026-12-13.
- Now: Error, no flag.
- Codes: `TcRnRedundantRecordWildcard`: GHC-15932 (a `..` in a record
  pattern that binds no variable: the pattern names every field, or the
  constructor has none), an error with the warning's message.
- Groups: `-Wall`.
- Files: compiler 7, docs 1, testsuite 24, CLAUDE.md; corpus 6 (one commit
  with `-Wunused-record-wildcards`).
- Lines: +180 −119, net +61 (the expected outputs of the tests turned
  compile_fail, two helper modules, the users guide's prose and the
  CLAUDE.md paragraph; shared with `-Wunused-record-wildcards`).
- Notes: A nullary record wildcard (`f T{..}` for `data T = T`, GHC
  proposal 496) binds nothing, so it is always an error; a construction
  `T{..}` is never checked. `sweep.rb` and `scan-corpus-rw.rb` find the
  sites; a test suite the scan cannot typecheck shows its in the tier run.

`-Wunused-record-wildcards`

- Deleted: 2026-12-13.
- Now: Error, no flag.
- Codes: `TcRnUnusedRecordWildcard`: GHC-83475 (a `..` in a record pattern
  none of whose bound variables the right-hand side uses), an error with
  the warning's message.
- Groups: `-Wall`.
- Files: compiler 7, docs 1, testsuite 24, CLAUDE.md; corpus 6 (one commit
  with `-Wredundant-record-wildcards`).
- Lines: +180 −119, net +61 (shared with `-Wredundant-record-wildcards`).
- Notes: The renamer reports it, so a module with one shows none of its
  typechecker diagnostics; a construction `C{..}` in the right-hand side
  uses the pattern's binders, and a GHCi prompt statement's binders count
  as used.

`-Wunused-do-bind`

- Deleted: 2026-12-13.
- Now: Error, no flag.
- Codes: `DsUnusedDoBind`: GHC-81995 (a `do` statement other than the
  last, or one at the GHCi prompt, whose result is neither bound nor of
  type `()`), an error with the warning's message; its hint reads "Discard
  it explicitly by saying ‘_ <- e’" now.
- Groups: `-Wall`.
- Files: compiler 8, docs 2, testsuite 163, library tests 37, nofib 8, utils
  4, Cabal fixture 2, CLAUDE.md; corpus 248 and the manifest (one commit
  with `-Wwrong-do-bind`).
- Lines: +755 −672, net +83 (the flag tests' header comments and the
  users guide's prose; shared with `-Wwrong-do-bind`).
- Notes: A result of type `()`, `Any` or `UnusedType` passes. Fix by shape:
  a combinator's underscore form (`mapM_`), a signature for a bare type
  variable, `void e` where the file or package uses `void`, else `_ <- e`.

`-Wwrong-do-bind`

- Deleted: 2026-12-13.
- Now: Error, no flag.
- Codes: `DsWrongDoBind`: GHC-08838 (a `do` statement discarding an action
  of the block's own monad, `do { return (return 3); blah }`), an error
  with the warning's message, checked before GHC-81995 now that both are
  always on, so the nested shape keeps its own code.
- Groups: `-Wdefault`.
- Files: compiler 8, docs 2, testsuite 163, library tests 37, nofib 8, utils
  4, Cabal fixture 2, CLAUDE.md; corpus 248 and the manifest (one commit
  with `-Wunused-do-bind`).
- Lines: +755 −672, net +83 (shared with `-Wunused-do-bind`).
- Notes: GHC reported the nested shape under the general code whenever
  `-Wunused-do-bind` was on, and under this one otherwise; the checks are
  reordered so that the code stays reachable (T3263-2 shows both).

`-Wnot`

- Deleted: 2026-12-13.
- Now: Gone. A deprecated spelling of `-w`, which turns every warning off.
- Codes: none.
- Groups: none; a spelling of `-w`.
- Files: compiler 36, libraries 84, utils 8, ghc 3, linters 1, nofib 2,
  testsuite 267, docs 4, `build-warnings/` 1, hadrian 7, CLAUDE.md; corpus
  909 (one commit with the other flags of 2026-12-13).
- Lines: +552 −864, net −312 (shared with the other flags of 2026-12-13).
- Notes: The `-fwarn-⟨wflag⟩` and `-fno-warn-⟨wflag⟩` spellings of every
  flag went in the same commit: an old spelling in a pragma is GHC-04924,
  on the command line a usage error.

`-Wbadly-staged-types`

- Deleted: 2026-12-13.
- Now: Gone. The deprecated old name of `-Wbadly-levelled-types`, which
  stays.
- Codes: none; the name controlled `-Wbadly-levelled-types`.
- Groups: `-Wdefault`, through the current name.
- Files: compiler 36, libraries 84, utils 8, ghc 3, linters 1, nofib 2,
  testsuite 267, docs 4, `build-warnings/` 1, hadrian 7, CLAUDE.md; corpus
  909 (one commit with the other flags of 2026-12-13).
- Lines: +552 −864, net −312 (shared with the other flags of 2026-12-13).
- Notes: The current name is the only spelling.

`-Wcompat-unqualified-imports`

- Deleted: 2026-12-13.
- Now: Gone. Deprecated at the fork point ("This warning no
  longer does anything; see GHC #24904"): no check ran under it.
- Codes: `TcRnCompatUnqualifiedImport`: GHC-82347, `Outdated` already.
- Groups: none.
- Files: compiler 36, libraries 84, utils 8, ghc 3, linters 1, nofib 2,
  testsuite 267, docs 4, `build-warnings/` 1, hadrian 7, CLAUDE.md; corpus
  909 (one commit with the other flags of 2026-12-13).
- Lines: +552 −864, net −312 (shared with the other flags of 2026-12-13).
- Notes: The tests of the deprecation message (T17244A, B, C) are deleted.

`-Wduplicate-constraints`

- Deleted: 2026-12-13.
- Now: Gone. A deprecated name subsumed by `-Wredundant-constraints`,
  which stays; the flag enabled that check under the old name.
- Codes: none; the name controlled `-Wredundant-constraints`.
- Groups: none.
- Files: compiler 36, libraries 84, utils 8, ghc 3, linters 1, nofib 2,
  testsuite 267, docs 4, `build-warnings/` 1, hadrian 7, CLAUDE.md; corpus
  909 (one commit with the other flags of 2026-12-13).
- Lines: +552 −864, net −312 (shared with the other flags of 2026-12-13).
- Notes: The current name is the only spelling.

`-Wforall-identifier`

- Deleted: 2026-12-13.
- Now: Gone. Deprecated at the fork point ("forall is no longer a valid
  identifier"): no check ran under it.
- Codes: `TcRnForallIdentifier`: GHC-64088, `Outdated` already.
- Groups: none.
- Files: compiler 36, libraries 84, utils 8, ghc 3, linters 1, nofib 2,
  testsuite 267, docs 4, `build-warnings/` 1, hadrian 7, CLAUDE.md; corpus
  909 (one commit with the other flags of 2026-12-13).
- Lines: +552 −864, net −312 (shared with the other flags of 2026-12-13).
- Notes: No file of the tree or the corpus named the flag.

`-Wimplicit-kind-vars`

- Deleted: 2026-12-13.
- Now: Gone. Deprecated at the fork point ("it is now an error"): no
  check ran under it.
- Codes: none.
- Groups: none.
- Files: compiler 36, libraries 84, utils 8, ghc 3, linters 1, nofib 2,
  testsuite 267, docs 4, `build-warnings/` 1, hadrian 7, CLAUDE.md; corpus
  909 (one commit with the other flags of 2026-12-13).
- Lines: +552 −864, net −312 (shared with the other flags of 2026-12-13).
- Notes: No file of the tree or the corpus named the flag.

`-Wloopy-superclass-solve`

- Deleted: 2026-12-13.
- Now: Gone. Deprecated at the fork point ("it is now an error"): no
  check ran under it.
- Codes: `TcRnLoopySuperclassSolve`: GHC-36038, `Outdated` already.
- Groups: none.
- Files: compiler 36, libraries 84, utils 8, ghc 3, linters 1, nofib 2,
  testsuite 267, docs 4, `build-warnings/` 1, hadrian 7, CLAUDE.md; corpus
  909 (one commit with the other flags of 2026-12-13).
- Lines: +552 −864, net −312 (shared with the other flags of 2026-12-13).
- Notes: No file of the tree or the corpus named the flag.

`-Wmissing-exported-sigs`

- Deleted: 2026-12-13.
- Now: Gone. The deprecated old name of
  `-Wmissing-exported-signatures`, which stays.
- Codes: none; the name controlled `-Wmissing-exported-signatures`.
- Groups: none.
- Files: compiler 36, libraries 84, utils 8, ghc 3, linters 1, nofib 2,
  testsuite 267, docs 4, `build-warnings/` 1, hadrian 7, CLAUDE.md; corpus
  909 (one commit with the other flags of 2026-12-13).
- Lines: +552 −864, net −312 (shared with the other flags of 2026-12-13).
- Notes: The current name is the only spelling.

`-Wmissing-local-sigs`

- Deleted: 2026-12-13.
- Now: Gone. The deprecated old name of `-Wmissing-local-signatures`,
  which stays.
- Codes: none; the name controlled `-Wmissing-local-signatures`.
- Groups: none.
- Files: compiler 36, libraries 84, utils 8, ghc 3, linters 1, nofib 2,
  testsuite 267, docs 4, `build-warnings/` 1, hadrian 7, CLAUDE.md; corpus
  909 (one commit with the other flags of 2026-12-13).
- Lines: +552 −864, net −312 (shared with the other flags of 2026-12-13).
- Notes: The current name is the only spelling.

`-Wmissing-monadfail-instances`

- Deleted: 2026-12-13.
- Now: Gone. Deprecated at the fork point ("fail is no longer a
  method of Monad"): no check ran under it.
- Codes: none.
- Groups: none.
- Files: compiler 36, libraries 84, utils 8, ghc 3, linters 1, nofib 2,
  testsuite 267, docs 4, `build-warnings/` 1, hadrian 7, CLAUDE.md; corpus
  909 (one commit with the other flags of 2026-12-13).
- Lines: +552 −864, net −312 (shared with the other flags of 2026-12-13).
- Notes: No file of the tree or the corpus named the flag.

`-Wnoncanonical-monadfail-instances`

- Deleted: 2026-12-13.
- Now: Gone. Deprecated at the fork point ("fail is no
  longer a method of Monad"): no check ran under it.
- Codes: none.
- Groups: none.
- Files: compiler 36, libraries 84, utils 8, ghc 3, linters 1, nofib 2,
  testsuite 267, docs 4, `build-warnings/` 1, hadrian 7, CLAUDE.md; corpus
  909 (one commit with the other flags of 2026-12-13).
- Lines: +552 −864, net −312 (shared with the other flags of 2026-12-13).
- Notes: Named only in cabal `ghc-options` under `impl(ghc < 8.8)`
  conditions (Cabal, Cabal-syntax, cabal-install, cabal-install-solver,
  parsec and 24 corpus cabal files), which go.

`-Wsemigroup`

- Deleted: 2026-12-13.
- Now: Gone. Deprecated at the fork point ("Semigroup is now a superclass of
  Monoid"): no check ran under it.
- Codes: none.
- Groups: none.
- Files: compiler 36, libraries 84, utils 8, ghc 3, linters 1, nofib 2,
  testsuite 267, docs 4, `build-warnings/` 1, hadrian 7, CLAUDE.md; corpus
  909 (one commit with the other flags of 2026-12-13).
- Lines: +552 −864, net −312 (shared with the other flags of 2026-12-13).
- Notes: No file of the tree or the corpus named the flag.

`-Wwarnings-deprecations`

- Deleted: 2026-12-13.
- Now: Gone. The compatibility spelling of `-Wdeprecations`, the
  default warning category of `WARNING` and `DEPRECATED` pragmas, which
  stays.
- Codes: none; the name controlled the `deprecations` category.
- Groups: `-Wdefault`, as the category is on by default.
- Files: compiler 36, libraries 84, utils 8, ghc 3, linters 1, nofib 2,
  testsuite 267, docs 4, `build-warnings/` 1, hadrian 7, CLAUDE.md; corpus
  909 (one commit with the other flags of 2026-12-13).
- Lines: +552 −864, net −312 (shared with the other flags of 2026-12-13).
- Notes: `strip.rb` renames it in corpus pragmas and cabal options
  (`RENAMED_WARNINGS`); hspec-discover writes `-Wno-deprecations` into the
  Spec header it generates.

`-Wpattern-namespace-specifier`

- Deleted: 2026-12-14.
- Now: Gone with the syntax: `import M (pattern P)` and `module M (pattern
  P)` are parse errors, and `data P` is the form (ExplicitNamespaces is
  hard-coded on); `-Wcompat` is empty.
- Codes: `PsWarnPatternNamespaceSpecifier`: GHC-68383, `Outdated`; the
  hints `SuggestDataKeyword` and `ImportItemRemovePattern` and the AST
  constructor `IEPattern` went with it.
- Groups: `-Wcompat`.
- Files: compiler 36, docs 3, testsuite 15, libraries 61, utils 8, m4 1,
  hadrian 3, flake.nix, flake.lock, README.md, CLAUDE.md,
  `build-warnings/baseline.txt`; corpus 170 and the manifest,
  `lib/strip.rb`.
- Lines: +552 −647, net −95.
- Notes: The bootstrap moves to GHC 9.14.1 in this commit (flake.nix pins
  nixos-26.05): 9.12 has no `data` in those lists, and the stage-0 sources
  hold 230 such items, which would otherwise need both forms under CPP.

`-Wtabs`

- Deleted: 2026-12-14.
- Now: Error, no flag. A tab character the lexer meets as whitespace in code
  stops the module (one report per module, with the count); a tab inside a
  comment, a string or a character literal is accepted.
- Codes: `PsWarnTab`: GHC-94817, an error with the warning's message and its
  hint.
- Groups: `-Wdefault`.
- Files: compiler 5, docs 2, testsuite 34, nofib 324, libraries 14, utils 1,
  hadrian 1, CLAUDE.md; corpus 958 and the manifest, `lib/strip.rb`.
- Lines: +14,608 −14,606, net +2 (the tab tests' expectations).
- Notes: A tab in layout was read as advancing to the next multiple of eight
  columns, so `tools/detab.rb` replaces each reported tab with spaces
  up to that column and nothing else moves; 141,243 tabs in 907 corpus
  files, 132,509 of them git-annex's.

`-Wunrecognised-pragmas`

- Deleted: 2026-12-14.
- Now: Error, no flag. A `{-# NAME ... #-}` whose name the lexer does not
  know stops the module; `HLINT` is accepted silently, and the hugs-era
  set GHC ignored (`OPTIONS_HUGS`, `CFILES`, ...) is unrecognised like any
  other.
- Codes: `PsWarnUnrecognisedPragma`, renamed `PsErrUnrecognisedPragma`:
  GHC-42044, an error with the warning's message and suggestion.
- Groups: `-Wdefault`.
- Files: compiler 11, docs 2, testsuite 16, libraries 4, library tests 1,
  nofib 1, utils 1, `.gitlab` 1, CLAUDE.md; corpus 22 and the manifest,
  `lib/strip.rb`.
- Lines: +184 −146, net +38 (the tests' error expectations and the header
  comments).
- Notes: The lexer reports the pragma and skips it as a comment, so the
  parse goes on. `tools/scan-pragma-names.rb` lists every pragma name
  of the tree and corpus by text; a CPP macro looks like a pragma to it.

`-Wmisplaced-pragmas`

- Deleted: 2026-12-14.
- Now: Error, no flag. A `LANGUAGE`, `OPTIONS_GHC` or `OPTIONS_HADDOCK`
  pragma after the module header stops the module before it is parsed, with
  the hint to move it into the header.
- Codes: `PsWarnMisplacedPragma`, renamed `PsErrMisplacedPragma`:
  GHC-28007, an error with the warning's message and hint.
- Groups: `-Wdefault`.
- Files: as for `-Wunrecognised-pragmas` (one commit).
- Lines: +184 −146, net +38 (shared with `-Wunrecognised-pragmas`).
- Notes: A file `#include`d after a module header carries its header
  pragmas into the body (pretty's test, hartel's prelude). The header scan
  runs on the source before CPP and again on its output.

`-Woverflowed-literals`

- Deleted: 2026-12-14.
- Now: Error, no flag. An integral literal whose value does not fit the type
  it is used at, in an expression or a pattern, boxed, unboxed or extended,
  stops the module; a literal with a leading minus is checked as the negated
  value.
- Codes: `DsOverflowedLiterals`: GHC-97441, an error with the warning's
  message and hint.
- Groups: `-Wdefault`.
- Files: compiler 6, docs 2, testsuite 50 (seven new expectations),
  CLAUDE.md; corpus `lib/strip.rb` alone.
- Lines: +247 −232, net +15 (the tests' error expectations against the
  deleted wraparound samples).
- Notes: GHC wrapped the literal. A test of the wrap is compile_fail; an
  incidental overflow is written in range or narrowed through `fromInteger`.

`-Wempty-enumerations`

- Deleted: 2026-12-14.
- Now: Error, no flag. An arithmetic sequence of integral or character
  literals whose bounds make it empty stops the module; a sequence with a
  bound that is not a literal is not checked.
- Codes: `DsEmptyEnumeration`: GHC-10190, an error with the warning's
  message.
- Groups: `-Wdefault`.
- Files: as for `-Woverflowed-literals` (one commit).
- Lines: +247 −232, net +15 (shared with `-Woverflowed-literals`).
- Notes: Measured with `build-warnings/sweep.rb` (14 sites in the testsuite)
  and `tools/scan-corpus-lits.rb` (none in 1,256 components).

`-Wderiving-typeable`

- Deleted: 2026-12-14.
- Now: Error, no flag. `Typeable` in a deriving clause, or a standalone
  `deriving instance Typeable T`, stops the module; every type has had its
  instance since GHC 7.10 and the declaration did nothing.
- Codes: `TcRnUselessTypeable`: GHC-90584, an error ("Typeable cannot be
  derived: every type has a Typeable instance already").
- Groups: `-Wall`.
- Files: compiler 5, docs 4, libraries 42, library tests 1, hadrian 2,
  testsuite 72, CLAUDE.md; corpus 887 and the manifest, `lib/strip.rb`.
- Lines: +222 −331, net −109 (the deleted clauses, declarations and imports;
  the manifest and corpus excluded).
- Notes: `tools/rewrite-dt.rb` deletes the Typeable items and
  standalone declarations by text, then the Typeable import they alone used
  (an item, a declaration, or a whole import of Data.Typeable or Data.Data
  no name of which the module uses).

`-Widentities`

- Deleted: 2026-12-14.
- Now: Error, no flag. A call of `fromIntegral`, `realToFrac`, `toInteger`
  or `toRational` at a type `T -> T` stops the module; the left-hand side of
  a RULE and the call of a SPECIALISE pragma are exempt.
- Codes: `DsIdentitiesFound`: GHC-04214, an error ("converts a type to
  itself: omit it").
- Groups: none (it was off by default and outside `-Wall`).
- Files: compiler 19, libraries 34, utils 3, docs 1, testsuite 16, nofib 3,
  CLAUDE.md; corpus 200 (153 modules of 55 packages, 45 cabal files,
  strip.rb and ghcwrap.rb) and the manifest.
- Lines: +242 −212, net +30.
- Notes: The exemption reads the `Nothing` that `zapUnspecables` leaves in
  `dsl_unspecables` on a RULE left-hand side and a SPECIALISE call, where
  the two `unsetWOptM` of the flag were; a `dsl_generated` bit exempts
  derived code. Platform-dependent identities (ghc-internal's FD.hs) are the
  x86_64 ones.

`-Wunused-type-patterns`

- Deleted: 2026-12-14.
- Now: Error, no flag. A type variable bound by the patterns of a type
  family or data family instance and not used on the right-hand side stops
  the module; one used twice in the patterns, or a class instance variable
  of an associated type, is used, and an underscore name is never reported.
- Codes: `TcRnUnusedName` with the `UnusedNameTypePattern` provenance:
  GHC-40910, an error with the warning's message.
- Groups: none (outside `-Wall`).
- Files: compiler 20, libraries 2, utils 8, docs 2, testsuite 444,
  CLAUDE.md; corpus 84 modules of 28 packages, 2 cabal files and strip.rb,
  and the manifest.
- Lines: +1248 −1241, net +7.
- Notes: The last unused-binder flag. The fix is `_`, or `_name` for a
  binder of an explicit `forall`, which a wildcard cannot be;
  `rewrite-utp.rb` does both.

`-Winline-rule-shadowing`

- Deleted: 2026-12-15.
- Now: Error, no flag. A RULE whose head function, or a function applied in
  one of its argument patterns, may inline before the rule can fire, or
  whose argument function has a competing rule, one the user wrote or a
  class method's selector rule, stops the module; a primitive operation's
  folding rules do not compete.
- Codes: `DsRuleMightInlineFirst`: GHC-95396 and
  `DsAnotherRuleMightFireFirst`: GHC-87502, errors with the warnings'
  messages and hints.
- Groups: `-Wdefault`.
- Files: compiler 12, libraries 16, docs 2, testsuite 70, hadrian 1,
  CLAUDE.md; corpus 22 modules of 8 packages, 3 cabal files and strip.rb,
  and the manifest.
- Lines: +485 −613, net −128 (the Arrow and Category rules and the group
  pass's lax mode gone).
- Notes: The fix is an `INLINE [n]` or `NOINLINE [n]` pragma on the
  function, or deleting the rule: ghc-internal's 16 Arrow and Category rules
  on class methods are gone, Prim.Ext's 43 cast-cancelling rules stay.

`-Wrule-lhs-equalities`

- Deleted: 2026-12-15.
- Now: Error, no flag. A RULE whose left-hand side gives rise to equality
  constraints GHC cannot quantify over stops the module; GHC 9.14 dropped
  the rule with a warning, planning the error for 9.18.
- Codes: `TcRnRuleLhsEqualities`: GHC-53522, an error with the warning's
  message less its "Discarding" and "NB" lines.
- Groups: `-Wdefault`.
- Files: as for `-Winline-rule-shadowing` (one commit).
- Lines: as for `-Winline-rule-shadowing`.
- Notes: A type application on the left-hand side does not help, the
  equality arises before the family reduces; delete the rule, as
  mono-traversable's five.

`-Wuseless-specialisations`

- Deleted: 2026-12-15, with its alias `-Wuseless-specializations`.
- Now: Error, no flag, for a SPECIALISE pragma GHC cannot act on: one for a
  class method selector or one for a NOINLINE function. A pragma that
  specialises no dictionary away is accepted silently: GHC warned about it
  as dubious but kept the specialisation (#25389), and that check is
  deleted.
- Codes: `DsUselessSpecialisePragma` for a class method: GHC-93315, for a
  NOINLINE function: GHC-38524, errors with the warning's message; the
  dubious case's GHC-66582 is Outdated.
- Groups: `-Wdefault`.
- Files: as for `-Winline-rule-shadowing` (one commit).
- Lines: as for `-Winline-rule-shadowing`.
- Notes: Five tests lose their GHC-66582 warning (T10251, T8537, T13123,
  TcSpecPragmas, SpecMultipleTysMono); OpaqueParseWarn1 is compile_fail.

`-Wunusable-unpack-pragmas`

- Deleted: 2026-12-15.
- Now: Error, no flag. An `{-# UNPACK #-}` pragma GHC cannot honour, on a
  function type, a recursive use of the type, a sum it cannot unpack or a
  family application with no instance in scope, stops the module; an
  indefinite Backpack unit and `-O0` stay exempt.
- Codes: `TcRnBadFieldAnnotation` with `UnusableUnpackPragma`: GHC-40091, an
  error with the warning's message less its "Ignoring".
- Groups: `-Wdefault`.
- Files: as for `-Winline-rule-shadowing` (one commit).
- Lines: as for `-Winline-rule-shadowing`.
- Notes: GHC.Tc.TyCl's group retry loses its strict and lax passes: a group
  with such a pragma fails like one with a kind error, is retried, and fails
  for good if the pragma stays unusable.

`-Wredundant-strictness-flags`

- Deleted: 2026-12-15.
- Now: Error, no flag. A `!` or `~` on a field of unlifted type stops the
  module; GHC had the check off by default.
- Codes: `TcRnBangOnUnliftedType`: GHC-55666 and
  `TcRnLazyBangOnUnliftedType`: GHC-71444, errors with the warnings'
  messages.
- Groups: none (off by default).
- Files: as for `-Winline-rule-shadowing` (one commit).
- Lines: as for `-Winline-rule-shadowing`.
- Notes: Measured with the sweep (15 test sites), the corpus scan (basement,
  unordered-containers) and a clean rebuild of stage 1, which found six tree
  sites a warm measurement root had skipped; the fix drops the flag.

`-Wsimplifiable-class-constraints`

- Deleted: 2026-12-15.
- Now: Gone. A class constraint in a signature that a top-level instance
  could simplify (`Eq [a] => ...`) is accepted silently; GHC checked it only
  under NoMonoLocalBinds, which went in the same commit.
- Codes: GHC-62412, `TcRnSimplifiableConstraint`, retired (`Outdated`).
- Groups: `-Wdefault`.
- Files: as for `MonoLocalBinds` in `DELETED-EXTENSIONS.md` (one commit).
- Lines: as for `MonoLocalBinds`.
- Notes: The check returned at once under MonoLocalBinds, now hard-coded
  on; its test T13526 went, and T15322 and SomethingShowable keep their
  points without the warning.

`-Wgadt-mono-local-binds`

- Deleted: 2026-12-15.
- Now: Gone. A match on a GADT, or on a pattern synonym whose provided
  context holds an equality, never warns; GHC warned only under
  NoMonoLocalBinds.
- Codes: GHC-58008, `TcRnGADTMonoLocalBinds`, retired (`Outdated`).
- Groups: `-Wdefault`.
- Files: as for `MonoLocalBinds` in `DELETED-EXTENSIONS.md` (one commit).
- Lines: as for `MonoLocalBinds`.
- Notes: `warnMonoLocalBinds` in GHC.Tc.Gen.Pat went with its two calls;
  its tests T20485 and T20485a went.

`-Winvalid-haddock`

- Deleted: 2026-12-17.
- Now: Error, no flag, under `-haddock`: a documentation comment that
  attaches to nothing (in an expression, on a `where`-bound binding, before
  the imports, in an instance body), or a second one for an entity, stops
  the module; GHC discarded it. Without `-haddock` nothing is checked.
- Codes: `PsWarnHaddockInvalidPos` and `PsWarnHaddockIgnoreMulti`, renamed
  `PsErrHaddockInvalidPos` and `PsErrHaddockIgnoreMulti`: GHC-94458 and
  GHC-05641, errors with a line saying what to do.
- Groups: none (off by default).
- Files: compiler 7, docs 2, libraries 12, utils 2, testsuite 13, tools 3,
  CLAUDE.md, `hadrian/`; corpus 29 cabal files and the manifest,
  `lib/strip.rb`.
- Lines: +432 −233, net +199 (the scan, rewrite and manifest tools, the
  errors' second line in the tests' expectations, the CLAUDE.md paragraph).
- Notes: Hadrian compiles every stage-1 library with `-haddock`; a fresh
  measurement root with the flag appended found 26 sites, Downsweep's pragma
  hid 15. A plain `--` can expose the doc lines the comment had absorbed.

`-Wambiguous-fields`

- Deleted: 2026-12-17.
- Now: Error, no flag. A record update whose fields more than one type in
  scope has, which GHC resolved by the type the update is checked against
  or by a signature on the record expression (deprecated by proposal 366),
  stops the module.
- Codes: `TcRnAmbiguousRecordUpdate`: GHC-02256, an error whose message
  names the three fixes in place of GHC's deprecation notice.
- Groups: `-Wdefault`.
- Files: compiler 6, docs 3, testsuite 18, tools 1, CLAUDE.md; corpus
  `lib/strip.rb` alone.
- Lines: +217 −158, net +59 (the corpus scan tool, the CLAUDE.md
  paragraph, the error descriptions in the users' guide).
- Notes: Module qualification fixes it only for types from different
  modules; for one module's types, update a field only one type has or
  build with the constructor. Sites: 9 in the testsuite, none in the corpus.

`-Wderiving-defaults`

- Deleted: 2026-12-17.
- Now: Error, no flag. Under both DeriveAnyClass and
  GeneralizedNewtypeDeriving, a newtype deriving a class stock deriving
  cannot handle, with no strategy, stops the module; GHC picked
  DeriveAnyClass.
- Codes: `TcRnDerivingDefaults`: GHC-20042, an error that says which
  strategies to write; the DerivingStrategies hint is gone.
- Groups: `-Wdefault`.
- Files: as for `-Wambiguous-fields` (one commit).
- Lines: as for `-Wambiguous-fields`.
- Notes: T16179 is compile_fail; T15839a (its duplicate) and T15839b (the
  `-Wno-` form) went. No tree or corpus site.

`-Wname-shadowing`

- Deleted: 2026-12-17.
- Now: Error, no flag. A local binding, a pattern variable, a type variable
  of an explicit `forall` or a rule binder that has the name of an
  enclosing local binding, a top-level definition or an unqualified import
  stops the module. Exempt: an underscore name, a variable named like a
  record field (puns always on since 2026-12-23), a GHCi prompt
  statement's own binders, derived code.
- Codes: `TcRnShadowedName`: GHC-63397, an error.
- Groups: `-Wall`.
- Files: compiler 487, testsuite 460, nofib 211, libraries 140, tools 19,
  utils 15, docs 4, ghc 2, hadrian 1, CLAUDE.md; corpus 628 (626 package
  files of 121 manifest entries, `manifest.yaml`, `lib/strip.rb`).
- Lines: +16,647 −15,516, net +1,131.
- Notes: `tools/hie-rename/` renames from HIE files; HIE omits some
  operands (backtick and left sections, record-update targets), which
  `unrecorded.rb` lists. In a CPP file a lone prime stops macro expansion.

`-Wnoncanonical-monoid-instances`

- Deleted: 2026-12-18.
- Now: Error, no flag. A Monoid instance's `mappend` other than `mappend =
  (<>)`, and a Semigroup instance's `(<>)` defined through `mappend`
  (`(<>) = mappend` or its eta-expansion), stop the module.
- Codes: `TcRnNonCanonicalDefinition` (`NonCanonicalMonoid`): GHC-50928,
  an error.
- Groups: `-Wdefault`.
- Files: compiler 6, testsuite 6, tools 3, docs 2, ghc 1, CLAUDE.md,
  TODO.md; corpus 25 (19 sources, 4 cabal files, `manifest.yaml`,
  `lib/strip.rb`).
- Lines: +365 −97, net +268 (three measurement tools, the new test, the
  CLAUDE.md paragraph and the error's description in the users' guide).
- Notes: The eta-expanded `(<>)` is the fork's addition (`isEtaAliasMG`);
  `mappend x y = x <> y` is still reported. The monad flag followed the
  same day, with the same check.

`-Wnoncanonical-monad-instances`

- Deleted: 2026-12-18.
- Now: Error, no flag. A Monad instance's `return` other than `return =
  pure` or `(>>)` other than `(>>) = (*>)`, and an Applicative instance's
  `pure` or `(*>)` defined through `return` or `(>>)` (the alias or its
  eta-expansion), stop the module.
- Codes: `TcRnNonCanonicalDefinition` (`NonCanonicalMonad`): GHC-22705,
  an error.
- Groups: `-Wdefault`.
- Files: testsuite 24, libraries 8, compiler 6, nofib 6, utils 4, docs 2,
  tools 2, ghc 1, hadrian 1, CLAUDE.md, TODO.md; corpus 74 (20 sources, 52
  cabal files, `manifest.yaml`, `lib/strip.rb`).
- Lines: +362 −316, net +46.
- Notes: The flag was set positively in Hadrian and many cabal files, each
  an unrecognised flag now. A should_fail test is made canonical, since
  the renamer's error would pre-empt its own.

`-Wunicode-bidirectional-format-characters`

- Deleted: 2026-12-18.
- Now: Error, no flag. A Unicode explicit bidirectional formatting character
  (U+202A to U+202E, U+2066 to U+2069) anywhere in the text the parser
  reads, comments and literals included, stops the module before it is
  parsed.
- Codes: `PsWarnBidirectionalFormatChars`, renamed
  `PsErrBidirectionalFormatChars`: GHC-03272, an error.
- Groups: `-Wdefault`.
- Files: compiler 6, docs 2, testsuite 2, CLAUDE.md, TODO.md; corpus 1
  (`lib/strip.rb`).
- Lines: +82 −41, net +41.
- Notes: No source in the tree or the corpus held such a character; the
  check precedes parsing, so a text scan is the record. A literal writes the
  character as an escape.

`-Wdeprecated-pragmas`

- Deleted: 2026-12-19.
- Now: Error, no flag. A SPECIALISE pragma on a function name with several
  comma-separated type signatures stops the module in the parser; one
  pragma per signature is the form.
- Codes: `PsWarnSpecMultipleTypeAscription`, renamed
  `PsErrSpecMultipleTypeAscription`: GHC-73026, an error.
  `TcRnNonOverloadedSpecialisePragma`: GHC-35827, outdated.
- Groups: `-Wdefault`.
- Files: compiler 20, utils 2, docs 2, testsuite 8, CLAUDE.md, TODO.md; corpus 4
  (`lib/strip.rb`, `manifest.yaml`, stringsearch in 2 copies).
- Lines: +95 −262, net −167.
- Notes: The parser was the only producer of the AST's `SpecSig`, which
  goes with its renamer, typechecker, quote, HIE and printer cases and
  GHC-35827's warning.

`-Wunused-packages`

- Deleted: 2026-12-20 (an error by default since 2026-12-08).
- Now: Error, no flag, for a complete home unit: the targets `ghc --make`
  or `ghc -M` took from the command line, each unit with one of them.
  GHCi, `ghc -e`, `runghc` and GHC API programs are never checked.
- Codes: GHC-42258, `DriverUnusedPackages`, an error naming the home unit.
- Groups: none.
- Files: compiler 11, ghc 2, libraries 8, utils 3, testsuite 41, docs 2,
  tools 1, CLAUDE.md, TODO.md; corpus 56 (51 cabal files, doctest's two
  modules, a libtests wrapper, `lib/strip.rb`, `manifest.yaml`).
- Lines: +362 −264, net +98 (the Note on the rule, the manifest-note
  tool and the regression test).
- Notes: A dependency used otherwise than through an import (a Backpack
  signature's filler) is imported empty; plugins, re-exported modules,
  environment files and on-the-fly instantiations are never reported.

`-Wtrustworthy-safe`

- Deleted: 2026-12-31 (on by default since 2026-12-13, when 181 corpus
  modules of 17 packages were marked Safe).
- Now: Error, no flag. A module marked `Trustworthy` that safe inference
  finds safe stops the compile; `Safe` is the right mark. A module with
  RULES, which `Safe` drops, is exempt. A module that declares no level is
  not reported, nor an hs-boot file, for which nothing is inferred.
- Codes: GHC-19244, `DriverMarkedTrustworthyButInferredSafe`, an error that
  names the fix.
- Groups: `-Wall`.
- Files: compiler 12, libraries 13, docs 4, testsuite 42, build-warnings 1,
  hadrian 1, tools 1, AGENTS.md, TODO.md; corpus 83 (34 modules, 2
  hs-boot files and time-compat's cabal file in 4 copies marked, 41 cabal
  files and lens's pragma in 2 copies drop the flag, `lib/strip.rb`,
  `manifest.yaml`).
- Lines: +542 −152, net +390 (the hs-boot rules, in the same commit:
  their checks, their tests and the records).
- Notes: GeneralizedNewtypeDeriving, on in GHC2021 and GHC2024, is unsafe
  for inference, so only a Haskell2010 or Haskell98 module can fail. A module
  safe on one platform only takes its mark under CPP (IO.Encoding.CodePage).

## Changed defaults

A flag kept, with its default changed; the fields are as above, with
**Changed** for the date and **Now** for the new default.

`-fmax-pmcheck-models`

- Changed: 2026-12-09.
- Now: 10,000 by default (GHC's 30), and a match that needs more models
  than the limit allows is an error with no flag: the pattern-match
  checker never continues with an unrefined model set, which could report
  a match as non-exhaustive that is not or miss a redundant clause, each
  an error here.
- Codes: GHC-61505, `DsMaxPmCheckModelsReached`, an error naming the flag
  (it was a warning with no flag, printed only when the approximate check
  found something to report).
- Groups: none (an `-f` flag).
- Files: compiler 13, testsuite 10, nofib 1, docs 1, CLAUDE.md;
  corpus 7 (`typecheck.rb`, `manifest.yaml`, five package files).
- Lines: +949 −783, net +166 (ConstantFold's folding tables in chunks
  of five rules, X86 CodeGen's dyadic MachOps moved to a function of their
  own; pmcOrPatsLimit is a new test).
- Notes: Three shapes defeat any limit: a guard chain or view-pattern
  table, a string literal pattern (expanded per character), a where-bound
  match inheriting its equation's uncovered set; five modules carry pragmas.

`-Wterm-variable-capture`

- Changed: 2026-12-23.
- Now: In `-Wall` (upstream in no group): a type variable a signature
  quantifies implicitly under the name of a term variable in scope warns
  under `-Wall`, since RequiredTypeArguments reads such a name as the term.
- Codes: GHC-54201, `TcRnCapturedTermName`, kept; its bracket says
  `(in -Wall)`.
- Groups: `-Wall` (was none).
- Files: compiler 23, libraries 20, utils 3, testsuite 12, docs 1, tools
  2; corpus 3 (alex's wrapper template in both copies, `manifest.yaml`).
- Lines: +388 −235, net +153 (the two tools; the renames are one for one).
- Notes: `tools/rename-tvc.rb` renames a signature's variable to a primed
  name; an instance head's or a pattern signature's variable scopes wider,
  so those took hand edits. Hadrian's `-Wall` makes the build the count.

## Deleted warning categories

A warning category is a name a `WARNING in "x-name"` pragma gives and a
`-Wx-name` flag controls; the flag parser accepts any name, so deleting a
category means deleting what defines it. The count at the top is of flags.

`-Wx-partial`

- Deleted: 2026-12-10.
- Now: The functions the category warned about are gone: `head`, `tail`,
  `init` and `last` are not in `GHC.Internal.List`, so not in `Prelude`,
  `Data.List`, `GHC.List` or `GHC.OldList`, and a use is a scope error
  (GHC-88464); no pragma defines the category, and `-Wx-partial` or
  `-Wno-x-partial` parses as any `-Wx-⟨category⟩` does and controls nothing.
- Codes: GHC-63394 (`TcRnPragmaWarning`), kept for the other categories and
  the plain `WARNING` and `DEPRECATED` pragmas.
- Groups: `-Wdefault` (every `-Wx-⟨category⟩` is on by default, and in
  `-Wextended-warnings`).
- Files: compiler 95, libraries 75, utils 12, ghc 2, testsuite 170, nofib
  107, docs 2, build-warnings 1, hadrian 3, CLAUDE.md; corpus 863 (861
  package files, `manifest.yaml`, `typecheck.rb`).
- Lines: +2190 −2067, net +123 (the CPP pairs that keep a hiding clause for
  the bootstrap base, Hadrian's Paths rewrite, the CLAUDE.md paragraphs and
  the testsuite's re-accepted expected outputs).
- Notes: Sites from HIE files (`sweep.rb --hie`); a use is `NE.head
  (expectNonEmpty xs)` (compiler) or `maybe (error ..) NE.head (NE.nonEmpty
  xs)`; a stage-0 module keeps a hiding clause under CPP.
