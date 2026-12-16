#!/usr/bin/env ruby
# frozen_string_literal: true
# Exact-string edits for the incomplete-record-selectors removal: the
# testsuite's flag tests, the strip list. Each old text must occur once.
R = File.expand_path('..', __dir__)
def edit(path, pairs)
  full = File.join(R, path)
  text = File.read(full)
  pairs.each do |old, new|
    n = text.scan(old).size
    abort "#{path}: #{n} matches for #{old.inspect[0, 70]}" unless n == 1
    text = text.sub(old, new)
  end
  File.write(full, text)
  puts "edited #{path} (#{pairs.size})"
end
def retag(path, shift = 0)
  full = File.join(R, path)
  text = File.read(full)
  n = text.scan(' warning: [GHC-').size
  text = text.gsub(/ warning: \[GHC-(17335|86894)\] \[-Wincomplete-record-selectors \(in -Wall\)\]/, ' error: [GHC-\1]')
  text = text.gsub(/^([A-Za-z0-9_]+\.hs):(\d+):(\d+):/) { "#{$1}:#{$2.to_i + shift}:#{$3}:" } if shift != 0
  File.write(full, text)
  puts "retagged #{path} (#{n})"
end

edit('testsuite/tests/pmcheck/should_compile/all.T', [
  ["test('DsIncompleteRecSel1', normal, compile, ['-Wincomplete-record-selectors'])\n",
   "test('DsIncompleteRecSel1', normal, compile_fail, [''])\n"],
  ["test('DsIncompleteRecSel2', normal, compile, ['-Wincomplete-record-selectors'])\n",
   "test('DsIncompleteRecSel2', normal, compile_fail, [''])\n"],
  ["test('DsIncompleteRecSel3', [collect_compiler_stats('bytes allocated', 10)], compile, ['-Wincomplete-record-selectors'])\n",
   "test('DsIncompleteRecSel3', [collect_compiler_stats('bytes allocated', 10)], compile_fail, [''])\n"],
  ["test('T25749', normal, compile, ['-Wincomplete-record-selectors'])\n",
   "test('T25749', normal, compile, [''])\n"],
  ["test('T24824', normal, compile, ['-package ghc -Wincomplete-record-selectors'])\n",
   "test('T24824', normal, compile, ['-package ghc'])\n"],
  ["test('T24891', normal, compile, ['-Wincomplete-record-selectors'])\n",
   "test('T24891', normal, compile_fail, [''])\n"]
])
edit('testsuite/tests/typecheck/should_compile/all.T', [
  ["test('TcIncompleteRecSel', normal, compile, ['-Wincomplete-record-selectors'])\n",
   "test('TcIncompleteRecSel', normal, compile_fail, [''])\n"]
])
edit('testsuite/tests/overloadedrecflds/should_compile/all.T', [
  ["test('T26686', normal, compile, [''])\n", "test('T26686', normal, compile_fail, [''])\n"]
])
edit('testsuite/tests/overloadedrecflds/should_compile/T26686.hs', [
  ["{-# OPTIONS_GHC -Wincomplete-record-selectors #-}\n\n", '']
])
%w[pmcheck/should_compile/DsIncompleteRecSel1 pmcheck/should_compile/DsIncompleteRecSel2
   pmcheck/should_compile/DsIncompleteRecSel3 pmcheck/should_compile/T24891
   typecheck/should_compile/TcIncompleteRecSel].each { |t| retag("testsuite/tests/#{t}.stderr") }
retag('testsuite/tests/overloadedrecflds/should_compile/T26686.stderr', -2)

# T23492: an equation for NoFields gives the selector sites long-distance
# information; the HIE query points move down by the added lines.
edit('testsuite/tests/hiefile/should_run/T23492.hs', [
  ["f :: PartialFieldSelector -> Bool\nf x = a x\n",
   "f :: PartialFieldSelector -> Bool\nf NoFields = error \"f: NoFields\"\nf x = a x\n"],
  ["g :: PartialFieldSelector -> Bool\ng x = x.a\n",
   "g :: PartialFieldSelector -> Bool\ng NoFields = error \"g: NoFields\"\ng x = x.a\n"],
  ["p2 = (29,7)\np3 = (34,7)\np4 = (34,8)\np5 = (34,9)\n",
   "p2 = (30,7)\np3 = (36,7)\np4 = (36,8)\np5 = (36,9)\n"]
])
edit('testsuite/tests/hiefile/should_run/T23492.stdout', [
  ["At (29,7), got type: PartialFieldSelector -> Bool\nAt (34,7), got type: PartialFieldSelector\nAt (34,8), got type: PartialFieldSelector\nAt (34,9), got type: Bool\n",
   "At (30,7), got type: PartialFieldSelector -> Bool\nAt (36,7), got type: PartialFieldSelector\nAt (36,8), got type: PartialFieldSelector\nAt (36,9), got type: Bool\n"]
])

# record_upd: op4 and op2 applied through ($) are unsaturated selectors;
# the two selections become matches with the error alternative.
edit('testsuite/tests/programs/record_upd/Main.hs', [
  ["main = print (op4 $\n" \
   "              update2 True $\n" \
   "              MkT3 { op4 = op2 $\n" \
   "                           update1 (1::Int) $\n" \
   "                           MkT1 { op1 = True, op2 = error \"op2\" },\n" \
   "                     op5 = error \"op5\"\n" \
   "              })\n",
   "main = print (case update2 True $\n" \
   "                   MkT3 { op4 = case update1 (1::Int) $\n" \
   "                                     MkT1 { op1 = True, op2 = error \"op2\" } of\n" \
   "                                  MkT1 { op2 = v } -> v\n" \
   "                                  _ -> error \"No match in record selector op2\",\n" \
   "                          op5 = error \"op5\"\n" \
   "                   } of\n" \
   "                MkT3 { op4 = v } -> v\n" \
   "                _ -> error \"No match in record selector op4\")\n"]
])

edit('external-packages/lib/strip.rb', [
  ["                        duplicate-exports missing-fields\n                        missing-methods].freeze\n",
   "                        duplicate-exports missing-fields\n                        missing-methods incomplete-record-selectors].freeze\n"]
])
