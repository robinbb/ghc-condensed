#!/usr/bin/env ruby
# frozen_string_literal: true
# The records after X86 CodeGen lost its pragma: CLAUDE.md's paragraph
# (three pragma modules; the dyadic split as the long-distance example;
# the allocation figure), DELETED-WARNINGS.md's Notes (five modules), the
# commit draft and the memory file. Exact replacements; aborts on a miss.
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
Dir.chdir(ROOT)
def rep(s, old, new, what)
  abort "#{what}: #{s.scan(old).size} matches for #{old[0, 50].inspect}" unless s.scan(old).size == 1
  s.sub(old) { new }
end

# ---- CLAUDE.md: the paragraph, joined, edited, rewrapped ---------------------
p = 'CLAUDE.md'
lines = File.read(p).lines
s = lines.index { |l| l.start_with?('The checker never approximates either:') } or abort 'no paragraph'
e = (s...lines.size).find { |i| lines[i] == "\n" } or abort 'no end'
b = lines[s...e].join.gsub("\n", ' ').strip
b = rep(b, "haddock's pass over the compiler allocates 35 percent more, 19 GB of it in X86 CodeGen, and the limit only caps",
        "haddock's pass over the compiler allocated 35 percent more before X86 CodeGen was restructured, 19 GB of it there, and the limit only caps", 'claude 1')
b = rep(b, "a where-bound function inherits its equation's uncovered set as long-distance information (texmath's `matchedPair`, StgToCmm's `is_cmp_op`: lift it to the top level, or raise the limit).",
        "a where-bound function inherits its equation's uncovered set as long-distance information (texmath's `matchedPair`, StgToCmm's `is_cmp_op`, and the vector helpers in the `where` of `getRegister'`'s dyadic-MachOp equation in X86 CodeGen, behind forty nested-pattern equations, which cost 19 GB under a 200,000 pragma: lift the helper to the top level, or the equation itself, as `getRegisterDyadic`, 1.8 GB).", 'claude 2')
b = rep(b, "A module whose need is sane carries an `OPTIONS_GHC -fmax-pmcheck-models` pragma with the measured limit: four compiler modules up to 200,000 (X86 CodeGen's `condIntCode'`, 2.3 GB, 20 s), texmath's Typst writer 100,000,",
        "A module whose need is sane carries an `OPTIONS_GHC -fmax-pmcheck-models` pragma with the measured limit: three compiler modules up to 50,000 (Pmc/Solver/Types, Coercion/Opt, Iface/Type), texmath's Typst writer 100,000,", 'claude 3')
out = []
cur = +''
b.split(/\s+/).each do |w|
  if cur.empty? then cur = w.dup
  elsif cur.size + 1 + w.size <= 76 then cur << ' ' << w
  else out << cur; cur = w.dup
  end
end
out << cur
File.write(p, (lines[0...s] + [out.join("\n") + "\n"] + lines[e..]).join)
puts 'edited CLAUDE.md'

# ---- DELETED-WARNINGS.md ------------------------------------------------------
p = 'DELETED-WARNINGS.md'
s = File.read(p)
s = rep(s, "  match inheriting its equation's uncovered set. Six modules carry a\n  pragma with their measured limit.\n",
        "  match inheriting its equation's uncovered set. Five modules carry a\n  pragma with their measured limit.\n", 'record')
File.write(p, s)
puts 'edited DELETED-WARNINGS.md'

# ---- the commit draft ----------------------------------------------------------
p = '_build-work/commit-pmc.txt'
s = File.read(p)
s = rep(s, "Four modules carry an `OPTIONS_GHC\n-fmax-pmcheck-models` pragma with the limit measured for them:\nGHC.HsToCore.Pmc.Solver.Types 20,000 (`coreExprAsPmLit`),\nGHC.Core.Coercion.Opt 50,000 (`opt_trans_rule`), GHC.Iface.Type 50,000\n(`defaultIfaceTyVarsOfKind`), GHC.CmmToAsm.X86.CodeGen 200,000\n(`condIntCode'`, 2.3 GB and up to 20 s per compile, 19 GB allocated). The\nnofib program",
        "GHC.CmmToAsm.X86.CodeGen needed 200,000 models\nand allocated 19 GB (6 s) for the vector-shuffle helpers in the `where`\nof `getRegister'`'s dyadic-MachOp equation, which inherited the models\nthe forty nested-pattern equations before it had left: the equation is a\ncall to a top-level `getRegisterDyadic` holding its body and `where`\nverbatim, and the four 16-element mask guards of `vector_shuffle_int8x16`\ncompare the list (`is == [..]`) instead of matching it, after which the\nmodule allocates 1.8 GB. Three modules carry an `OPTIONS_GHC\n-fmax-pmcheck-models` pragma with the limit measured for them:\nGHC.HsToCore.Pmc.Solver.Types 20,000 (`coreExprAsPmLit`),\nGHC.Core.Coercion.Opt 50,000 (`opt_trans_rule`), GHC.Iface.Type 50,000\n(`defaultIfaceTyVarsOfKind`). The nofib program", 'commit')
File.write(p, s)
puts 'edited the commit draft'

# ---- memory ------------------------------------------------------------------
p = '/home/anon/.claude/projects/-home-anon-repos-robinbb-ghc-condensed/memory/pmcheck-limit-error.md'
s = File.read(p)
s = rep(s, "50,000, Iface/Type 50,000, X86 CodeGen 200,000 (2.3 GB, 7-20 s),\npurescript Entailment 50,000",
        "50,000, Iface/Type 50,000, purescript Entailment 50,000", 'memory 1')
s = rep(s, "**Why:**", "X86 CodeGen's 200,000 pragma (19 GB, the haddock.compiler +35 percent)\nwas replaced on the user's request: its site was the vector-shuffle\nhelpers in the where of getRegister'\x27s dyadic-MachOp equation (LDI from\nforty nested-pattern equations; condIntCode' was only the first-reported\nsite); the equation became a call to a top-level getRegisterDyadic with\nthe body and where moved verbatim after getRegister', and the four\n16-element mask pattern guards became `is == [..]`; 1.8 GB, 0.7 s, passes\nat 10,000 (not at 2,000). The runner's command-line cache was emptied by\na parallel read-back race once; it is rebuilt from the Session.hs command\nin the conversation and no longer written back from the cache.\n\n**Why:**", 'memory 2')
File.write(p, s)
puts 'edited memory'
