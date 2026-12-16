#!/usr/bin/env ruby
# frozen_string_literal: true
# The records after the differential test against HEAD's compiler and the
# per-module attribution: CLAUDE.md's paragraph (the cost sentence; the
# verification method), the commit draft (the X86 sentence; the cost
# sentence) and the memory file. Paragraphs are joined, edited and
# greedy-filled at 76; aborts on a miss.
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
Dir.chdir(ROOT)
def rep(s, old, new, what)
  abort "#{what}: #{s.scan(old).size} matches for #{old[0, 50].inspect}" unless s.scan(old).size == 1
  s.sub(old) { new }
end
def wrap(b)
  out = []
  cur = +''
  b.split(/\s+/).each do |w|
    if cur.empty? then cur = w.dup
    elsif cur.size + 1 + w.size <= 76 then cur << ' ' << w
    else out << cur; cur = w.dup
    end
  end
  out << cur
  out.join("\n")
end

# ---- CLAUDE.md ----------------------------------------------------------------
p = 'CLAUDE.md'
lines = File.read(p).lines
s = lines.index { |l| l.start_with?('The checker never approximates either:') } or abort 'no paragraph'
e = (s...lines.size).find { |i| lines[i] == "\n" } or abort 'no end'
b = lines[s...e].join.gsub("\n", ' ').strip
b = rep(b, "haddock's pass over the compiler allocated 35 percent more before X86 CodeGen was restructured, 19 GB of it there, and the limit only caps",
        "the change added 12.9 GB to a one-shot typecheck of the compiler's sources against HEAD's compiler, 9.1 GB of it the three pragma modules' precise checks (Coercion/Opt 6.5), 3.8 the default's rise on the other modules (PrimOps 1.8), 0.3 the restructured X86 CodeGen, which cost 19 GB under its pragma before (haddock.compiler shows +21 percent against a baseline of 2026-11-27 that the previous round already sat 8.5 above: the perf notes are written only on a clean tree, so a change's own delta is read from the previous round's test log), and the limit only caps", 'claude cost')
b = rep(b, "so a typecheck scan is a first pass, not the record.",
        "so a typecheck scan is a first pass, not the record. A restructuring of the native code generator or of a folding-rule table is verified against HEAD's compiler, built in the live root with `compiler/` stashed (`tools/build-head.rb`, 12 minutes; its binary and libHSghc snapshotted, the root rebuilt afterwards): `tools/asm-diff.rb` compiles the SIMD tests under two instruction sets and 100 compiler modules at -O2 to assembly with both compilers, the limit pinned, and compares byte for byte, with the compiler's allocation per compilation (the X86 and ConstantFold rewrites of 2026-12-09: 288 files identical, 171.9 GB on both sides); `scan-alloc-oldnew.rb` and `attrib-pmc.rb` attribute the typecheck cost per module. Every SIMD test is `module Main`, so each compilation needs its own output directory (a stray `Main.hi` read by a parallel compilation shifts the uniques, and so the labels, of everything after it), and a snapshot taken while a build runs can be the new library: `cmp` it.", 'claude verify')
File.write(p, (lines[0...s] + [wrap(b) + "\n"] + lines[e..]).join)
puts 'edited CLAUDE.md'

# ---- the commit draft ----------------------------------------------------------
p = '_build-work/commit-pmc.txt'
paras = File.read(p).split("\n\n")
edits = [
  ["after which the module allocates 1.8 GB and passes at 3,000.",
   "after which the module allocates 1.8 GB and passes at 3,000. The restructuring changes no output: HEAD's compiler, built in the live root with `compiler/` stashed (`tools/build-head.rb`), and this one compile the SIMD tests under two instruction sets and 100 compiler modules at -O2 to byte-identical assembly (288 files) and allocate the same to the hundredth of a percent over those 294 compilations (`asm-diff.rb`, the limit pinned to 10,000 on both sides); ConstantFold's chunks are covered by the same run, and by Core, STG and Cmm dumps identical with their uniques."],
  ["The cost: haddock's typecheck and desugar pass over the compiler allocates 35 percent more (haddock.compiler), the precise check of the matches GHC throttled.",
   "The cost, against HEAD's compiler on a one-shot typecheck of the compiler's sources (`scan-alloc-oldnew.rb`, `attrib-pmc.rb`): 12.9 GB, 9.1 of it the three pragma modules' precise checks (Coercion/Opt 6.5), 3.8 the default's rise on the other 863 modules (PrimOps 1.8, Cmm/Opt 0.7), 0.3 the restructured X86 CodeGen, which cost 19 GB under a 200,000 pragma before. haddock.compiler shows +21 percent against its baseline of 2026-11-27 (455d83a, the last clean-tree run), which the previous round already sat 8.5 percent above, so this change's share of that pass is 27.7 GB, of which the one-shot measurement explains 12.9."]
]
edits.each do |old, new|
  hits = paras.each_index.select { |i| paras[i].gsub("\n", ' ').include?(old) }
  abort "#{hits.size} paragraphs match #{old[0, 40].inspect}" unless hits.size == 1
  i = hits.first
  paras[i] = wrap(paras[i].gsub("\n", ' ').sub(old) { new })
end
File.write(p, paras.join("\n\n"))
puts 'edited the commit draft'

# ---- memory ------------------------------------------------------------------
p = '/home/anon/.claude/projects/-home-anon-repos-robinbb-ghc-condensed/memory/pmcheck-limit-error.md'
s = File.read(p)
para = "Results (2026-12-09, afternoon): 288 assembly files byte-identical between HEAD's compiler and the new one, the compiler's allocation over the 294 compilations identical to 0.01 percent; Core, STG and optimised Cmm dumps of a SIMD test identical with uniques. The first run showed 76 SIMD files differing in label numbers only: the tool gave all SIMD tests of one flag set one output directory, every test is `module Main`, and a compilation that reads another test's stray `Main.hi` allocates uniques for its names and shifts every later label (confirmed with one compile into a directory holding simd001's Main.hi: the same 360-line diff); one output directory per compilation fixed it. Attribution (`attrib-pmc.rb`): this change adds 12.9 GB to the one-shot typecheck of the compiler's sources, 9.1 of it the three pragma modules (Coercion/Opt 6.5, Iface/Type 1.3, Solver/Types 1.1), 3.8 the default's rise on the other 863 modules (PrimOps 1.8, Cmm/Opt 0.65, AArch64 0.42, LA64 0.35), 0.3 the restructured X86 CodeGen, ConstantFold nothing; haddock.compiler's own delta since the previous round is 27.7 GB, so about half of that pass's increase is not explained by the one-shot measurement (unresolved). The final round: build 361 s, 0 warnings up, hand check 11/11, testsuite 11,138 tests with the five stat increases and nothing else, tiers 757/1,521/1,349 s fresh (726/1,480/1,313 before)."
s = rep(s, "\n**Why:**", "\n" + wrap(para) + "\n\n**Why:**", 'memory results')
File.write(p, s)
puts 'edited memory'
