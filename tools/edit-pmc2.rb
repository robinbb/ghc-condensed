#!/usr/bin/env ruby
# frozen_string_literal: true
# Round 3 of the model-limit error: the default rises from GHC's 30 to
# 10,000 (measured: at 30 the limit is reached in 41 compiler modules, 28
# test-root files and 6 corpus packages, at 10,000 in 5 compiler modules
# and one test, at no measurable cost); ConstantFold's folding-rule tables
# are matched in chunks of five rules and its caseRules has one guard per
# equation (no limit covers the whole tables: 25 GB at a million); four
# modules get a pragma with their measured limit; the expectations, the
# docs, CLAUDE.md and the hand check follow. Exact-string edits; aborts on
# the first miss. Session.hs's rewrite of round 2 is reverted beforehand
# (it passes at 10,000 as written).
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
S = '/tmp/claude-1000/-home-anon-repos-robinbb-ghc-condensed/c9c7574b-bb60-4e65-9776-df418a6fa15a/scratchpad'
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

# ---- the default ------------------------------------------------------------
edit('compiler/GHC/Driver/DynFlags.hs') do |src, path|
  replace_once(src, "        maxPmCheckModels        = 30,\n", "        maxPmCheckModels        = 10000,\n", path)
end
edit('docs/users_guide/using-warnings.rst') do |src, path|
  replace_once(src, "    :default: 30\n", "    :default: 10000\n", path)
end

# ---- ConstantFold ------------------------------------------------------------
cf = 'compiler/GHC/Core/Opt/ConstantFold.hs'
system('ruby', File.join(S, 'rewrite-constantfold.rb'), cf, cf) or abort 'caseRules rewrite failed'
%w[add sub mul].each do |t|
  system('ruby', File.join(S, 'rewrite-constantfold3.rb'), cf, cf, t, '5') or abort "#{t} chunking failed"
end

# ---- the pragmas -------------------------------------------------------------
PRAGMA = lambda do |fn, limit, what|
  "-- The pattern-match checker needs about #{limit} models for #{fn}: #{what}\n" \
  "-- A match over -fmax-pmcheck-models is an error in this compiler (the\n" \
  "-- default is 10,000), so the module raises the limit to what was measured.\n" \
  "{-# OPTIONS_GHC -fmax-pmcheck-models=#{limit} #-}\n"
end
edit('compiler/GHC/HsToCore/Pmc/Solver/Types.hs') do |src, path|
  old = "{-# LANGUAGE TypeFamilies        #-}\n"
  replace_once(src, old, old + PRAGMA.call('coreExprAsPmLit', 20_000, "its case over\n-- collectArgs has alternatives with several guards, which multiply the\n-- uncovered set."), path)
end
edit('compiler/GHC/Core/Coercion/Opt.hs') do |src, path|
  old = "{-# LANGUAGE CPP #-}\n"
  replace_once(src, old, old + PRAGMA.call('opt_trans_rule', 50_000, "a chain of alternatives\n-- with several guards each, which multiply the uncovered set."), path)
end
edit('compiler/GHC/Iface/Type.hs') do |src, path|
  old = "{-# LANGUAGE MultiWayIf, OverloadedRecordDot #-}\n"
  replace_once(src, old, old + PRAGMA.call("defaultIfaceTyVarsOfKind's go", 50_000, "its guards\n-- multiply the uncovered set of the enclosing match."), path)
end
edit('compiler/GHC/CmmToAsm/X86/CodeGen.hs') do |src, path|
  old = "{-# LANGUAGE MultiWayIf #-}\n"
  replace_once(src, old, old + PRAGMA.call("condIntCode'", 200_000, "its equations of nested\n-- Cmm patterns and guards multiply the uncovered set (2.3 GB, 20 s)."), path)
end

# ---- tests -------------------------------------------------------------------
T = 'testsuite/tests/pmcheck/should_compile'
%w[pmcOrPats PmSeriesG].each do |t|
  edit("#{T}/#{t}.stderr") do |src, path|
    replace_once(src, 'reached its limit of 30 models', 'reached its limit of 10000 models', path)
  end
end
File.write("#{T}/PmSeriesS.stderr", <<-'EOS')
S.hs:6:1: error: [GHC-62161]
    Pattern match(es) are non-exhaustive
    In an equation for ‘s’:
        Patterns of type ‘T’, ‘T’, ‘T’, ‘T’, ‘T’, ‘T’, ‘T’, ‘T’, ‘T’, ‘T’,
                         ‘T’, ‘T’, ‘T’, ‘T’, ‘T’, ‘T’, ‘T’, ‘T’, ‘T’, ‘T’ not matched:
            B _ B _ B _ B _ B _ B _ B _ B _ B _ B _
            B _ A B B _ B _ B _ B _ B _ B _ B _ B _
            B _ B _ A B B _ B _ B _ B _ B _ B _ B _
            B _ A B A B B _ B _ B _ B _ B _ B _ B _
            ...

EOS
File.write("#{T}/PmSeriesV.stderr", <<-'EOS')
V.hs:6:1: error: [GHC-62161]
    Pattern match(es) are non-exhaustive
    In an equation for ‘v’:
        Patterns of type ‘T’, ‘T’, ‘T’, ‘T’, ‘T’, ‘T’, ‘T’, ‘T’, ‘T’, ‘T’,
                         ‘T’, ‘T’, ‘T’, ‘T’, ‘T’, ‘T’, ‘T’, ‘T’, ‘T’, ‘T’, ‘T’ not matched:
            B A A A A A B _ _ _ _ _ _ _ _ _ _ _ _ _ _
            B A A A A A A B _ _ _ _ _ _ _ _ _ _ _ _ _
            B A A A A A A A B _ _ _ _ _ _ _ _ _ _ _ _
            B A A A A A A A A B _ _ _ _ _ _ _ _ _ _ _
            ...

EOS
puts "wrote #{T}/PmSeriesS.stderr and PmSeriesV.stderr"

# ---- CLAUDE.md ---------------------------------------------------------------
edit('CLAUDE.md') do |src, path|
  old = <<-'EOS'
parser under `-w` pays for (T20261, 5 percent more allocation). The
checker never approximates either: a match that needs more models than
`-fmax-pmcheck-models` allows (30) is an error with no flag, GHC-61505,
naming the flag, and desugaring stops at it, since GHC's continuing with
the unrefined model set could report a match as non-exhaustive that is
not, an error here, or miss a redundant clause; a module that reaches the
limit raises it with an `OPTIONS_GHC` pragma or simplifies the match. Never
reach for `considerAccessible` to get code past the checker: correct the
  EOS
  new = <<-'EOS'
parser under `-w` pays for (T20261, 5 percent more allocation). The
checker never approximates either: a match that needs more models than
`-fmax-pmcheck-models` allows is an error with no flag, GHC-61505, naming
the flag, and desugaring stops at it, since GHC's continuing with the
unrefined model set could report a match as non-exhaustive that is not,
an error here, or miss a redundant clause. The default is 10,000, not
GHC's 30: at 30 the limit was reached in 41 compiler modules, 28 files of
the test roots and 6 corpus packages, mostly by a nested or where-bound
match inheriting a large uncovered set, at 10,000 in five compiler
modules and one test, at no measurable cost in time or memory (T11195
passes in 0.2 s). A guard chain multiplies the uncovered set by the
number of guards of each alternative, as a table of view patterns does,
and no limit covers one: ConstantFold's folding-rule tables are matched
in chunks of five rules tried in order and its `caseRules` has one guard
per equation (the whole tables took 25 GB at a million), and four modules
whose chains need up to 200,000 models (X86 CodeGen's `condIntCode'`, 2.3
GB, 20 s) carry an `OPTIONS_GHC -fmax-pmcheck-models` pragma with the
measured limit. The measurement is a one-shot typecheck of every compiler
module with the stage0 compiler of the failed build and Hadrian's flags
(`tools/scan-compiler-pmc.rb`, `bucket-pmc.rb` for the limit each
needs), `build-warnings/sweep.rb` with that compiler, and
`external-packages/typecheck.rb` over every corpus component with
`TYPECHECK_GHC` set to it. Never
reach for `considerAccessible` to get code past the checker: correct the
  EOS
  src = replace_once(src, old, new, path)
  old = "  over `-fmax-pmcheck-models` is an error, not a throttled check.\n"
  new = "  over `-fmax-pmcheck-models` is an error, not a throttled check, and\n  the default limit is 10,000, measured the same day.\n"
  replace_once(src, old, new, path)
end

# ---- the hand check ----------------------------------------------------------
edit('_build-work/hand-pmc/run.rb') do |src, path|
  old = "out, st = run('-Wno-max-pmcheck-models', one)\n"
  new = <<-'EOS'
# The default limit is 10,000: the or-pattern explosion of pmcOrPats's
# careful reports it, and a match of a few thousand models passes.
ords = (['Ordering'] * 13).join(' -> ')
pats = (['(LT;GT)'] * 13).join(' ')
eqs = (['EQ'] * 13).join('      ')
orp = mod('OrPat', "{-# LANGUAGE OrPatterns #-}\nmodule OrPat where\ncareful :: #{ords} -> Bool -> Int\n" \
                   "careful #{pats} False = 1\ncareful #{pats} True  = 2\ncareful #{eqs}      _     = 3\n")
limited.call('the default limit is 10,000', orp, 10000, 1)
out, st = run('-Wno-max-pmcheck-models', one)
  EOS
  replace_once(src, old, new, path)
end
