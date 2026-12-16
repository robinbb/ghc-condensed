#!/usr/bin/env ruby
# frozen_string_literal: true
# The pattern-match checker never approximates: a match that needs more
# models than -fmax-pmcheck-models allows is an error with no flag (GHC-61505,
# naming the flag) and desugaring stops there, instead of GHC's continuing
# with the unrefined model set and warning only when that produced a report.
# Exact-string edits of the compiler, the docs, the tests whose expectations
# can be predicted, and CLAUDE.md; aborts on the first miss.
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
Dir.chdir(ROOT)

def edit(path)
  src = File.read(path)
  out = yield src.dup, path
  abort "#{path}: unchanged" if out == src
  File.write(path, out)
  puts "edited #{path}"
end

def replace_once(src, old, new, path)
  n = src.scan(old).size
  abort "#{path}: #{n} matches for #{old.lines.first.inspect}" unless n == 1
  src.sub(old) { new }
end

# ---- the report -------------------------------------------------------------
edit('compiler/GHC/HsToCore/Pmc.hs') do |src, path|
  old = <<-'EOS'
-- | Issue all the warnings
-- (redundancy, inaccessibility, exhaustiveness, redundant bangs).
reportWarnings :: DynFlags -> FormatReportWarningsMode ann -> DsMatchContext -> [Id] -> CheckResult CIRB -> DsM ()
reportWarnings dflags report_mode (DsMatchContext kind loc) vars
  CheckResult { cr_ret    = CIRB { cirb_inacc = inaccessible_rhss
                                 , cirb_red   = redundant_rhss
                                 , cirb_bangs = redundant_bangs }
              , cr_uncov  = uncovered
              , cr_approx = precision }
  = when (flag_i || flag_u || flag_b) $ do
      unc_examples <- getNFirstUncovered gen_mode vars (maxPatterns + 1) uncovered
      let exists_r = flag_i && notNull redundant_rhss
          exists_i = flag_i && notNull inaccessible_rhss
          exists_u = flag_u && notNull unc_examples
          exists_b = flag_b && notNull redundant_bangs
          approx   = precision == Approximate

      when (approx && (exists_u || exists_i)) $
        maybePutSrcSpanDs loc (diagnosticDs (DsMaxPmCheckModelsReached (maxPmCheckModels dflags)))

      when exists_b $ forM_ redundant_bangs $ \(SrcInfo (L l q)) ->
  EOS
  new = <<-'EOS'
-- | Issue all the diagnostics
-- (redundancy, inaccessibility, exhaustiveness, redundant bangs), or fail
-- the module when the check reached -fmax-pmcheck-models.
reportWarnings :: DynFlags -> FormatReportWarningsMode ann -> DsMatchContext -> [Id] -> CheckResult CIRB -> DsM ()
reportWarnings dflags report_mode (DsMatchContext kind loc) vars
  CheckResult { cr_ret    = CIRB { cirb_inacc = inaccessible_rhss
                                 , cirb_red   = redundant_rhss
                                 , cirb_bangs = redundant_bangs }
              , cr_uncov  = uncovered
              , cr_approx = precision }
  -- The check continued with an unrefined model set after the limit, so
  -- nothing it found is reported: the match is an error and desugaring
  -- stops here. See Note [Countering exponential blowup] in
  -- GHC.HsToCore.Pmc.Check.
  | precision == Approximate
  = atLoc (failWithDs (DsMaxPmCheckModelsReached (maxPmCheckModels dflags)))
  | otherwise
  = when (flag_i || flag_u || flag_b) $ do
      unc_examples <- getNFirstUncovered gen_mode vars (maxPatterns + 1) uncovered
      let exists_r = flag_i && notNull redundant_rhss
          exists_i = flag_i && notNull inaccessible_rhss
          exists_u = flag_u && notNull unc_examples
          exists_b = flag_b && notNull redundant_bangs

      when exists_b $ forM_ redundant_bangs $ \(SrcInfo (L l q)) ->
  EOS
  src = replace_once(src, old, new, path)
  old = <<-'EOS'
    maybePutSrcSpanDs l thing_inside =
      if isGeneratedSrcSpan l
      then return ()
      else putSrcSpanDs l thing_inside
  EOS
  new = <<-'EOS'
    maybePutSrcSpanDs l thing_inside =
      if isGeneratedSrcSpan l
      then return ()
      else putSrcSpanDs l thing_inside

    -- The error at the match's location, or at the enclosing one for a
    -- generated match (a derived instance).
    atLoc :: DsM a -> DsM a
    atLoc thing_inside
      | isGeneratedSrcSpan loc = thing_inside
      | otherwise              = putSrcSpanDs loc thing_inside
  EOS
  replace_once(src, old, new, path)
end

# ---- the checker's limit ---------------------------------------------------
edit('compiler/GHC/HsToCore/Pmc/Check.hs') do |src, path|
  old = <<-'EOS'
-- | @throttle limit old new@ returns @old@ if the number of 'Nabla's in @new@
-- is exceeding the given @limit@ and the @old@ number of 'Nabla's.
-- See Note [Countering exponential blowup].
  EOS
  new = <<-'EOS'
-- | @throttle limit old new@ returns @new@, or @old@ marked 'Approximate' if
-- the number of 'Nabla's in @new@ exceeds the given @limit@ and the @old@
-- number of 'Nabla's. The match is an error then, and @old@ only bounds the
-- work until it is reported. See Note [Countering exponential blowup].
  EOS
  src = replace_once(src, old, new, path)
  old = <<-'EOS'
But the Uncovered set we get out of the match is too large! We somehow have to
ensure not to make things worse than they are already, so we continue checking
with a singleton Uncovered set of the initial Nabla {}. Why is this
sound (wrt. the notion in GADTs Meet Their Match)? Well, it basically amounts
to forgetting that we matched against the first clause. The values represented
by {} are a superset of those represented by its two refinements {x≁True} and
{x~True,y≁True}.

This forgetfulness becomes very apparent in the example above: By continuing
with {} we don't detect the second clause as redundant, as it again covers the
same non-empty subset of {}. So we don't flag everything as redundant anymore,
but still will never flag something as redundant that isn't.

For exhaustivity, the converse applies: We will report @f@ as non-exhaustive
and report @f _ _@ as missing, which is a superset of the actual missing
matches. But soundness means we will never fail to report a missing match.

This mechanism is implemented in 'throttle'.
  EOS
  new = <<-'EOS'
But the Uncovered set we get out of the match is too large! GHC continued
checking with a singleton Uncovered set of the initial Nabla {}, which is
sound (wrt. the notion in GADTs Meet Their Match): it amounts to forgetting
that we matched against the first clause, and the values represented by {}
are a superset of those represented by its two refinements {x≁True} and
{x~True,y≁True}. But it is imprecise: the second clause is not detected as
redundant, as it again covers the same non-empty subset of {}, and @f@ is
reported as non-exhaustive with @f _ _@ missing, a superset of the actual
missing matches. Here both reports are errors with no flag, so a spurious one
would stop a module and a missed one would pass it. This compiler therefore
reports nothing from such a check: 'throttle' still continues with the old
set, marking the result 'Approximate', only so that the work until the match
is reported stays bounded, and 'reportWarnings' in GHC.HsToCore.Pmc then
fails the module with DsMaxPmCheckModelsReached, an error naming the flag,
and desugaring stops there. The user raises the limit for that module, or
simplifies the match.
  EOS
  replace_once(src, old, new, path)
end

edit('compiler/GHC/HsToCore/Pmc/Types.hs') do |src, path|
  old = "data Precision = Approximate | Precise\n  deriving (Eq, Show)\n"
  new = <<-'EOS'
-- | Whether the check stayed within -fmax-pmcheck-models. An 'Approximate'
-- result continued with an unrefined model set after the limit; nothing of
-- it is reported, the match is an error. See Note [Countering exponential
-- blowup] in GHC.HsToCore.Pmc.Check.
data Precision = Approximate | Precise
  deriving (Eq, Show)
  EOS
  replace_once(src, old, new, path)
end

# ---- the diagnostic --------------------------------------------------------
edit('compiler/GHC/HsToCore/Errors/Types.hs') do |src, path|
  old = "\n  | DsMaxPmCheckModelsReached !MaxPmCheckModels\n"
  new = <<-'EOS'

  -- The check of a match needed more models than -fmax-pmcheck-models
  -- allows: an error with no flag that stops desugaring (GHC continued
  -- with an unrefined model set and warned).
  | DsMaxPmCheckModelsReached !MaxPmCheckModels
  EOS
  replace_once(src, old, new, path)
end

edit('compiler/GHC/HsToCore/Errors/Ppr.hs') do |src, path|
  old = <<-'EOS'
    DsMaxPmCheckModelsReached limit
      -> mkSimpleDecorated $ vcat
           [ hang
               (text "Pattern match checker ran into -fmax-pmcheck-models="
                 <> int limit
                 <> text " limit, so")
               2
               (  bullet <+> text "Redundant clauses might not be reported at all"
               $$ bullet <+> text "Redundant clauses might be reported as inaccessible"
               $$ bullet <+> text "Patterns reported as unmatched might actually be matched")
           ]
  EOS
  new = <<-'EOS'
    DsMaxPmCheckModelsReached limit
      -> mkSimpleDecorated $
           text "Pattern match checker reached its limit of"
             <+> int limit <+> text "models on this match"
  EOS
  src = replace_once(src, old, new, path)
  replace_once(src, "    DsMaxPmCheckModelsReached{} -> WarningWithoutFlag\n",
               "    DsMaxPmCheckModelsReached{} -> ErrorWithoutFlag\n", path)
end

edit('compiler/GHC/Types/Hint/Ppr.hs') do |src, path|
  replace_once(src,
               "    SuggestIncreaseMaxPmCheckModels\n      -> text \"Increase the limit or resolve the warnings to suppress this message.\"\n",
               "    SuggestIncreaseMaxPmCheckModels\n      -> text \"Raise the limit with -fmax-pmcheck-models=N, or simplify the match.\"\n",
               path)
end

edit('compiler/GHC/Types/Hint.hs') do |src, path|
  old = <<-'EOS'
    {-| Suggests to increase the -fmax-pmcheck-models limit for the pattern match checker.

      Triggered by: 'GHC.HsToCore.Errors.Types.DsMaxPmCheckModelsReached'

      Test case(s): pmcheck/should_compile/TooManyDeltas
                    pmcheck/should_compile/TooManyDeltas
                    pmcheck/should_compile/T11822
    -}
  EOS
  new = <<-'EOS'
    {-| Suggests raising the -fmax-pmcheck-models limit of the pattern match
        checker, or simplifying the match that reached it.

      Triggered by: 'GHC.HsToCore.Errors.Types.DsMaxPmCheckModelsReached'

      Test case(s): pmcheck/should_compile/TooManyDeltas
                    pmcheck/should_compile/pmcOrPats
                    pmcheck/should_compile/PmSeriesS
    -}
  EOS
  replace_once(src, old, new, path)
end

# ---- docs ------------------------------------------------------------------
edit('docs/users_guide/using-warnings.rst') do |src, path|
  old = <<-'EOS'
    This can be exponential in the arity of the pattern and in the number of
    guards in some cases. The :ghc-flag:`-fmax-pmcheck-models=⟨n⟩` limit makes sure
    we scale polynomially in the number of patterns, by forgetting refined
    information gained from a partially successful match. For the above example,
    if we had a limit of 1, we would continue checking the next clause with the
    original, unrefined model.
  EOS
  new = <<-'EOS'
    This can be exponential in the arity of the pattern and in the number of
    guards in some cases. The :ghc-flag:`-fmax-pmcheck-models=⟨n⟩` limit bounds
    the number of models a clause may leave. A match that needs more is an
    error with no flag, GHC-61505, which names the flag, and the module stops
    there: the checker never continues with the original, unrefined model, as
    GHC did, since that could report a match as non-exhaustive that is not, or
    miss a redundant clause, each an error in this compiler. Raise the limit
    for that module, or simplify the match.
  EOS
  src = replace_once(src, old, new, path)
  old = <<-'EOS'
second pattern overlaps it. The checker runs on every module, under
``-w`` too, and it never reports a clause as redundant that is not, even
when ``-fmax-pmcheck-models`` cuts it short.
  EOS
  new = <<-'EOS'
second pattern overlaps it. The checker runs on every module, under
``-w`` too, and a match that needs more models than
:ghc-flag:`-fmax-pmcheck-models=⟨n⟩` allows is an error rather than checked
imprecisely.
  EOS
  replace_once(src, old, new, path)
end

# ---- tests -----------------------------------------------------------------
ERR = lambda do |file, line, limit|
  "#{file}:#{line}:1: error: [GHC-61505]\n" \
  "    Pattern match checker reached its limit of #{limit} models on this match\n" \
  "    Suggested fix:\n" \
  "      Raise the limit with -fmax-pmcheck-models=N, or simplify the match.\n\n"
end

T = 'testsuite/tests/pmcheck/should_compile'
File.write("#{T}/TooManyDeltas.hs", <<-'EOS')
-- | The functions here exploit matches of arity 2 that split the uncovered
-- set in two. Too many for -fmax-pmcheck-models=0! GHC went on with the
-- unrefined set and warned, with false positives on exhaustivity, redundant
-- clauses reported as inaccessible and redundant matches not reported. In
-- this compiler the first match that reaches the limit is an error naming
-- the flag, and desugaring stops there: f is reported, g and h are not.
module TooManyDeltas where

data T = A | B

-- | Reaches the limit: the error, at which desugaring stops.
f :: T -> T -> ()
f A A = ()

-- | Never checked: GHC reported the third clause as inaccessible, when
-- really it is redundant.
g :: T -> T -> ()
g _ A = ()
g A A = ()
g A A = ()
g _ _ = ()

-- | Never checked: GHC failed to report that the second clause is redundant.
h :: T -> T -> ()
h A A = ()
h A A = ()
h _ _ = ()
EOS
puts "wrote #{T}/TooManyDeltas.hs"
f_line = File.readlines("#{T}/TooManyDeltas.hs").index { |l| l.start_with?('f A A') } + 1
File.write("#{T}/TooManyDeltas.stderr", ERR.call('TooManyDeltas.hs', f_line, 0))
puts "wrote #{T}/TooManyDeltas.stderr (f at line #{f_line})"

edit("#{T}/pmcOrPats.stderr") do |src, path|
  i = src.index('pmcOrPats.hs:27:1: warning: [GHC-61505]') or abort "#{path}: no warning"
  src[0...i] + ERR.call('pmcOrPats.hs', 27, 30)
end
{ 'PmSeriesS' => ['S.hs', 6], 'PmSeriesV' => ['V.hs', 6], 'PmSeriesG' => ['G.hs', 10] }.each do |t, (file, line)|
  path = "#{T}/#{t}.stderr"
  abort "#{path}: unexpected shape" unless File.read(path).start_with?("#{file}:#{line}:1: warning: [GHC-61505]")
  File.write(path, ERR.call(file, line, 30))
  puts "wrote #{path}"
end

# ---- CLAUDE.md -------------------------------------------------------------
edit('CLAUDE.md') do |src, path|
  old = <<-'EOS'
every module (`needToRunPmCheck` is `requiresPMC`), which a generated
parser under `-w` pays for (T20261, 5 percent more allocation). Never
reach for `considerAccessible` to get code past the checker: correct the
  EOS
  new = <<-'EOS'
every module (`needToRunPmCheck` is `requiresPMC`), which a generated
parser under `-w` pays for (T20261, 5 percent more allocation). The
checker never approximates either: a match that needs more models than
`-fmax-pmcheck-models` allows (30) is an error with no flag, GHC-61505,
naming the flag, and desugaring stops at it, since GHC's continuing with
the unrefined model set could report a match as non-exhaustive that is
not, an error here, or miss a redundant clause; a module that reaches the
limit raises it with an `OPTIONS_GHC` pragma or simplifies the match. Never
reach for `considerAccessible` to get code past the checker: correct the
  EOS
  src = replace_once(src, old, new, path)
  old = <<-'EOS'
  that generalises into ambiguity gets a signature or an annotation, as
  a corpus patch or an in-tree edit, never a reconsideration.
  EOS
  new = <<-'EOS'
  that generalises into ambiguity gets a signature or an annotation, as
  a corpus patch or an in-tree edit, never a reconsideration. The
  pattern-match checker never approximates (decided 2026-12-09): a match
  over `-fmax-pmcheck-models` is an error, not a throttled check.
  EOS
  replace_once(src, old, new, path)
end
