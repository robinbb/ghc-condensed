#!/usr/bin/env ruby
# frozen_string_literal: true
# After round 3's testsuite: the desugarer takes a module's top-level
# bindings last first, so the limit error lands on the last such match and
# hides the earlier ones (TooManyDeltas's h; pmcOrPats's careful, which hid
# the or-pattern checks the test exists for, so careful moves to its own
# test pmcOrPatsLimit); nofib's anna has a clause that only approximation
# hid (precisely checked, it is redundant, an error here), deleted.
# Exact-string edits; aborts on the first miss.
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

ERR = lambda do |file, line, limit|
  "#{file}:#{line}:1: error: [GHC-61505]\n" \
  "    Pattern match checker reached its limit of #{limit} models on this match\n" \
  "    Suggested fix:\n" \
  "      Raise the limit with -fmax-pmcheck-models=N, or simplify the match.\n\n"
end
T = 'testsuite/tests/pmcheck/should_compile'

# ---- anna --------------------------------------------------------------------
edit('nofib/real/anna/TypeCheck5.hs') do |src, path|
  replace_once(src, "       pretty' _ _ = error \"pretty': unexpected arguments\"\n", '', path)
end

# ---- TooManyDeltas -----------------------------------------------------------
edit("#{T}/TooManyDeltas.hs") do |src, path|
  src = replace_once(src, <<-'EOS', <<-'EOS', path)
-- this compiler the first match that reaches the limit is an error naming
-- the flag, and desugaring stops there: f is reported, g and h are not.
  EOS
-- this compiler a match that reaches the limit is an error naming the
-- flag, and desugaring stops there; the desugarer takes a module's
-- bindings last first, so h is reported, g and f are not.
  EOS
  src = replace_once(src, "-- | Reaches the limit: the error, at which desugaring stops.\nf :: T -> T -> ()\n",
                     "-- | Never checked: GHC reported that a clause for _ _ is missing.\nf :: T -> T -> ()\n", path)
  replace_once(src, "-- | Never checked: GHC failed to report that the second clause is redundant.\nh :: T -> T -> ()\n",
               "-- | Reaches the limit: the error, at which desugaring stops. GHC failed to\n-- report that the second clause is redundant.\nh :: T -> T -> ()\n", path)
end
h_line = File.readlines("#{T}/TooManyDeltas.hs").index { |l| l.start_with?('h A A') } + 1
File.write("#{T}/TooManyDeltas.stderr", ERR.call('TooManyDeltas.hs', h_line, 0))
puts "wrote #{T}/TooManyDeltas.stderr (h at line #{h_line})"

# ---- pmcOrPats: careful moves to pmcOrPatsLimit -----------------------------
edit("#{T}/pmcOrPats.hs") do |src, path|
  src = replace_once(src, "import Data.Bool (Bool(False, True))\nimport Data.Ord (Ordering(EQ, GT, LT))\n", '', path)
  replace_once(src, <<-'EOS', '', path)

careful (LT;GT) (LT;GT) (LT;GT) (LT;GT) (LT;GT) (LT;GT) (LT;GT) (LT;GT) (LT;GT) (LT;GT) (LT;GT) (LT;GT) (LT;GT) False = 1
careful (LT;GT) (LT;GT) (LT;GT) (LT;GT) (LT;GT) (LT;GT) (LT;GT) (LT;GT) (LT;GT) (LT;GT) (LT;GT) (LT;GT) (LT;GT) True  = 2
careful EQ      EQ      EQ      EQ      EQ      EQ      EQ      EQ      EQ      EQ      EQ      EQ      EQ      _     = 3
  EOS
end
head_stderr = `git show HEAD:#{T}/pmcOrPats.stderr`
i = head_stderr.index('pmcOrPats.hs:27:1: warning: [GHC-61505]') or abort 'no careful block in the committed expectation'
File.write("#{T}/pmcOrPats.stderr", head_stderr[0...i])
puts "wrote #{T}/pmcOrPats.stderr (the or-pattern checks alone)"
File.write("#{T}/pmcOrPatsLimit.hs", <<-'EOS')
{-# LANGUAGE OrPatterns #-}

-- The or-pattern explosion that GHC throttled (it was pmcOrPats's careful):
-- in this compiler a match over -fmax-pmcheck-models is an error.
module PmcOrPatsLimit where

import Prelude (fromInteger)

import Data.Bool (Bool(False, True))
import Data.Ord (Ordering(EQ, GT, LT))
import Data.Int (Int)

careful :: Ordering -> Ordering -> Ordering -> Ordering -> Ordering -> Ordering -> Ordering -> Ordering -> Ordering -> Ordering -> Ordering -> Ordering -> Ordering -> Bool -> Int
careful (LT;GT) (LT;GT) (LT;GT) (LT;GT) (LT;GT) (LT;GT) (LT;GT) (LT;GT) (LT;GT) (LT;GT) (LT;GT) (LT;GT) (LT;GT) False = 1
careful (LT;GT) (LT;GT) (LT;GT) (LT;GT) (LT;GT) (LT;GT) (LT;GT) (LT;GT) (LT;GT) (LT;GT) (LT;GT) (LT;GT) (LT;GT) True  = 2
careful EQ      EQ      EQ      EQ      EQ      EQ      EQ      EQ      EQ      EQ      EQ      EQ      EQ      _     = 3
EOS
c_line = File.readlines("#{T}/pmcOrPatsLimit.hs").index { |l| l.start_with?('careful (LT') } + 1
File.write("#{T}/pmcOrPatsLimit.stderr", ERR.call('pmcOrPatsLimit.hs', c_line, 10_000))
puts "wrote #{T}/pmcOrPatsLimit.hs and .stderr (careful at line #{c_line})"
edit("#{T}/all.T") do |src, path|
  old = "test('pmcOrPats', collect_compiler_stats('bytes allocated',10), compile_fail, [''])\n"
  replace_once(src, old, old + "test('pmcOrPatsLimit', normal, compile_fail, [''])\n", path)
end

# ---- CLAUDE.md ---------------------------------------------------------------
edit('CLAUDE.md') do |src, path|
  replace_once(src, <<-'EOS', <<-'EOS', path)
`-fmax-pmcheck-models` allows is an error with no flag, GHC-61505, naming
the flag, and desugaring stops at it, since GHC's continuing with the
unrefined model set could report a match as non-exhaustive that is not,
an error here, or miss a redundant clause. The default is 10,000, not
  EOS
`-fmax-pmcheck-models` allows is an error with no flag, GHC-61505, naming
the flag, and desugaring stops at it (the desugarer takes a module's
top-level bindings last first, so the last such match is the one
reported), since GHC's continuing with the unrefined model set could
report a match as non-exhaustive that is not, an error here, or miss a
redundant clause, which the precise check then finds (nofib's anna had
one). The default is 10,000, not
  EOS
end
