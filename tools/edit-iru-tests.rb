#!/usr/bin/env ruby
# frozen_string_literal: true
# The testsuite after the incomplete-record-updates deletion: the flag
# out of pmcheck's all.T (T23520 and T12957a compile_fail with the error
# text); the recompilation test on an update through one pattern synonym
# with a missing-signature canary, its A files and Makefile; the
# exceptions test's runtime PatternMatchFail through a COMPLETE pragma
# that lies; T21898 and the pattern-synonym record tests with a COMPLETE
# pragma where the synonym covers the type and a match before the update
# where it does not; record_upd's updates after a match. Exact
# replacements; aborts on a miss.
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
Dir.chdir(ROOT)
def rep(path, old, new)
  s = File.read(path)
  n = s.scan(old).size
  abort "#{path}: #{n} matches for #{old[0, 60].inspect}" unless n == 1
  File.write(path, s.sub(old) { new })
end
T = 'testsuite/tests'
p = "#{T}/pmcheck/should_compile/all.T"
rep p, "test('T17783', normal, compile, ['-Wincomplete-record-updates'])", "test('T17783', normal, compile, [''])"
rep p, "test('T21360', normal, compile, ['-Wincomplete-record-updates'])", "test('T21360', normal, compile, [''])"
rep p, "test('T21360b', normal, compile, ['-Wincomplete-record-updates'])", "test('T21360b', normal, compile, [''])"
rep p, "test('T23520', normal, compile, ['-Wincomplete-record-updates'])", "test('T23520', normal, compile_fail, [''])"
rep p, "test('T12957', [], compile_fail, ['-Wincomplete-record-updates'])", "test('T12957', [], compile_fail, [''])"
rep p, "test('T12957a', [], compile, ['-fdefer-type-errors -Wincomplete-record-updates'])", "test('T12957a', [], compile_fail, ['-fdefer-type-errors'])"
File.write("#{T}/pmcheck/should_compile/T23520.stderr", <<-'EOS')
T23520.hs:7:7: error: [GHC-62161]
    Pattern match(es) are non-exhaustive
    In a record update: Patterns of type ‘T’ not matched: T2

EOS
File.write("#{T}/pmcheck/should_compile/T12957a.stderr", <<-'EOS')
T12957a.hs:23:35: error: [GHC-62161]
    Pattern match(es) are non-exhaustive
    In a record update:
        Patterns of type ‘Fields A’ not matched:
            AFields
            EmptyFields

EOS

# ---- RecompCompletePragma ----------------------------------------------------------
d = "#{T}/driver/RecompCompletePragma"
File.write("#{d}/RecompCompletePragmaB.hs", <<-'EOS')
module RecompCompletePragmaB where

import Prelude (fromInteger)

import RecompCompletePragmaA

-- An update through the pattern synonym's field from A: an error unless
-- a COMPLETE pragma says the synonym covers T
usePattern :: T -> T
usePattern r = r { pf = 0 }

-- No signature: the missing-signature warning shows each time this
-- module is recompiled
canary = ()
EOS
a = File.read("#{d}/RecompCompletePragmaA.hs")
{ 'A1' => "{-# COMPLETE P #-}\n",
  'A2' => "{-# COMPLETE P #-}\n{-# COMPLETE Z #-}\n",
  'A3' => "{-# COMPLETE P #-}\n{-# COMPLETE P, Q #-}\n{-# COMPLETE Z #-}\n",
  'A4' => "{-# COMPLETE P #-}\n{-# COMPLETE Q, P #-}\n{-# COMPLETE Z #-}\n" }.each do |n, pragmas|
  File.write("#{d}/#{n}.hs", a + "\n" + pragmas)
end
rep "#{d}/Makefile", <<-'OLD', <<-'NEW'
	'$(TEST_HC)' $(TEST_HC_OPTS) -c RecompCompletePragmaA.hs -Wall
	# First time there are two warnings
	'$(TEST_HC)' $(TEST_HC_OPTS) -c RecompCompletePragmaB.hs -Wall

	echo "Test 1: Adding COMPLETE causes recompilation"
OLD
	'$(TEST_HC)' $(TEST_HC_OPTS) -c RecompCompletePragmaA.hs -Wall
	# Without a COMPLETE pragma the update through P is an error (and the
	# canary warning shows beside it)
	-'$(TEST_HC)' $(TEST_HC_OPTS) -c RecompCompletePragmaB.hs -Wall && exit 1 \
		|| echo "Test 0: Without COMPLETE the update is an error"

	echo "Test 1: Adding COMPLETE causes recompilation"
NEW
File.write("#{d}/RecompCompletePragma.stderr", <<-'EOS')
RecompCompletePragmaB.hs:10:16: error: [GHC-62161]
    Pattern match(es) are non-exhaustive
    In a record update:
        Patterns of type ‘T’ not matched:
            MkT _
            MkU _

RecompCompletePragmaB.hs:14:1: warning: [GHC-38417] [-Wmissing-signatures (in -Wall)]
    Top-level binding with no type signature: canary :: ()

RecompCompletePragmaB.hs:14:1: warning: [GHC-38417] [-Wmissing-signatures (in -Wall)]
    Top-level binding with no type signature: canary :: ()

RecompCompletePragmaB.hs:14:1: warning: [GHC-38417] [-Wmissing-signatures (in -Wall)]
    Top-level binding with no type signature: canary :: ()

EOS
File.write("#{d}/RecompCompletePragma.stdout", <<-'EOS')
Test 0: Without COMPLETE the update is an error
Test 1: Adding COMPLETE causes recompilation
Test 2: Adding irrelevant COMPLETE does not cause recompilation
compilation IS NOT required
Test 3: Modifying relevant COMPLETE does cause recompilation
Test 4: Changing order of COMPLETE does not cause recompilation
compilation IS NOT required
EOS

# ---- exceptionsrun001 ----------------------------------------------------------------
p = 'libraries/base/tests/exceptionsrun001.hs'
rep p, <<-'OLD', <<-'NEW'
-- A record update is the one match that may still fail at runtime
data R = R1 { fld :: () } | R2

patMatchTest :: IO ()
patMatchTest = catch (case test1 R2 of { R2 -> return (); R1 {} -> return () })
  (\ex -> case ex of
          PatternMatchFail err -> putStr err)

test1 = \r -> r { fld = () }

guardTest = catch (case test2 of { R2 -> return (); R1 {} -> return () })
                  (\ex -> case ex of
                          PatternMatchFail err -> putStr err)

test2 = (\r -> r { fld = () }) (if all (==0) [1] then R1 { fld = () } else R2)
OLD
-- No match may fail by its own shape in this compiler (a record update
-- included); the one way left is a COMPLETE pragma that lies: IsR1 does
-- not cover R2
data R = R1 | R2

pattern IsR1 :: R
pattern IsR1 <- R1
{-# COMPLETE IsR1 #-}

patMatchTest :: IO ()
patMatchTest = catch (case test1 R2 of { R2 -> return (); R1 -> return () })
  (\ex -> case ex of
          PatternMatchFail err -> putStr err)

test1 = \r -> case r of IsR1 -> r

guardTest = catch (case test2 of { R2 -> return (); R1 -> return () })
                  (\ex -> case ex of
                          PatternMatchFail err -> putStr err)

test2 = (\r -> case r of IsR1 -> r) (if all (==0) [1] then R1 else R2)
NEW
s = File.read(p)
File.write(p, "{-# LANGUAGE PatternSynonyms #-}\n" + s) unless s.include?('PatternSynonyms')

# ---- T21898, the pattern-synonym record tests, record_upd ----------------------------
p = "#{T}/overloadedrecflds/should_compile/T21898.hs"
File.write(p, File.read(p) + "\n-- P covers every pair; the pragma says so, since a record update that may\n-- fail is an error in this compiler\n{-# COMPLETE P #-}\n")
p = "#{T}/patsyn/should_compile/records-compile.hs"
rep p, "import Prelude (fromInteger)\n", "import Prelude (error, fromInteger)\n"
rep p, <<-'OLD', <<-'NEW'
update :: [String]
update = ["String"] { x = "updated" }
OLD
-- The update after a match on the synonym: Single does not cover [], so
-- the update alone may fail, an error in this compiler
update :: [String]
update = case ["String"] of
  s@Single{} -> s { x = "updated" }
  _ -> error "update: not a Single"
NEW
p = "#{T}/patsyn/should_compile/records-poly.hs"
File.write(p, File.read(p) + "\n-- MyTuple covers every pair; the pragma says so, since a record update\n-- that may fail is an error in this compiler\n{-# COMPLETE MyTuple #-}\n")
p = "#{T}/patsyn/should_compile/records-prov-req.hs"
rep p, "import Prelude (fromInteger)\n", "import Prelude (error, fromInteger)\n"
rep p, <<-'OLD', <<-'NEW'
f3 :: T Int A
f3 = (MkT 42 A) { x = B }

f5 :: T Int A
f5 = (ExNumPat A) { x = B }
OLD
-- The updates through ExNumPat's field after a match on the synonym:
-- ExNumPat does not cover MkT 43 _, so the update alone may fail, an
-- error in this compiler
f3 :: T Int A
f3 = case MkT 42 A of
  t@ExNumPat{} -> t { x = B }
  _ -> error "f3: not an ExNumPat"

f5 :: T Int A
f5 = case ExNumPat A of
  t@ExNumPat{} -> t { x = B }
  _ -> error "f5: not an ExNumPat"
NEW
p = "#{T}/patsyn/should_compile/records-req-only.hs"
rep p, "p6 = p1 {j = False}\n", <<-'NEW'
-- The update after a match on the synonym: ReqNoProv does not cover
-- Nothing, so the update alone may fail, an error in this compiler
p6 = case p1 of
  r@ReqNoProv{} -> r {j = False}
  _ -> error "p6: Nothing"
NEW
p = "#{T}/patsyn/should_run/records-poly-update.hs"
rep p, "import System.IO (print)\n", "import System.IO (print)\nimport Prelude (error)\n"
rep p, <<-'OLD', <<-'NEW'
-- The record updates in 'p6' is desugared to the following, as per #18802:
-- p6 = case p1 of ReqNoProv x -> ReqNoProv A
-- (Details of this desugaring can be found in Note [Record Updates] in Tc.Gen.Expr)

p6 = p1 {j = A}
OLD
-- The record update in 'p6' is desugared to the following, as per #18802:
-- p6 = case p1 of ReqNoProv x -> ReqNoProv A
-- (Details of this desugaring can be found in Note [Record Updates] in Tc.Gen.Expr)
-- The match before it makes the update total: ReqNoProv does not cover
-- Nothing, and a record update that may fail is an error in this compiler.

p6 = case p1 of
  r@ReqNoProv{} -> r {j = A}
  _ -> error "p6: Nothing"
NEW
p = "#{T}/patsyn/should_run/records-run.hs"
rep p, "pattern Bi{a, b} = (a, b)\n", "pattern Bi{a, b} = (a, b)\n-- Bi covers every pair; the pragma says so, since a record update that\n-- may fail is an error in this compiler\n{-# COMPLETE Bi #-}\n"
p = "#{T}/programs/record_upd/Main.hs"
rep p, <<-'OLD', <<-'NEW'
update1 :: a2 -> T a b c d -> T a2 b c d2
update1 x t = t { op1 = x }
        -- NB: the MkT3.op4 case doesn't constrain the result because
        -- it doesn't have an op1 field

update2 :: a2 -> T a b c d -> T a2 b2 c2 d
update2 x t = t { op4 = x }
OLD
update1 :: a2 -> T a b c d -> T a2 b c d2
update1 x t = case t of
  MkT3 {} -> error "update1: MkT3 has no op1"
  _       -> t { op1 = x }
        -- NB: the MkT3.op4 case doesn't constrain the result because
        -- it doesn't have an op1 field; the match before each update
        -- makes it total (a record update that may fail is an error in
        -- this compiler)

update2 :: a2 -> T a b c d -> T a2 b2 c2 d
update2 x t = case t of
  MkT3 {} -> t { op4 = x }
  _       -> error "update2: only MkT3 has op4"
NEW
puts 'tests edited'
