#!/usr/bin/env ruby
# frozen_string_literal: true
# The records after Coercion/Opt lost its pragma: CLAUDE.md's paragraph
# (the guard-chain example, the pragma list, the cost attribution),
# DELETED-WARNINGS.md's Notes, the memory file. Joined, edited, rewrapped;
# aborts on a miss.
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
p = 'CLAUDE.md'
lines = File.read(p).lines
s = lines.index { |l| l.start_with?('The checker never approximates either:') } or abort 'no paragraph'
e = (s...lines.size).find { |i| lines[i] == "\n" } or abort 'no end'
b = lines[s...e].join.gsub("\n", ' ').strip
b = rep(b, "ShellCheck's `bashism` in three groups of fifteen equations each falling through to the next, and `caseRules` has one guard per equation);",
        "ShellCheck's `bashism` in three groups of fifteen equations each falling through to the next, Coercion/Opt's `opt_trans_rule` in five functions in rule order each falling through to the next, which needed 50,000 models and 6.7 GB as one function and pass at 100 with 0.2 GB apart, and `caseRules` has one guard per equation);", 'claude chain')
b = rep(b, "three compiler modules up to 50,000 (Pmc/Solver/Types, Coercion/Opt, Iface/Type), texmath's Typst writer 100,000,",
        "two compiler modules (Pmc/Solver/Types 20,000, Iface/Type 50,000), texmath's Typst writer 100,000,", 'claude pragmas')
b = rep(b, "9.1 GB of it the three pragma modules' precise checks (Coercion/Opt 6.5),",
        "9.1 GB of it three pragma modules' precise checks (Coercion/Opt 6.5, gone since its restructuring),", 'claude cost')
File.write(p, (lines[0...s] + [wrap(b) + "\n"] + lines[e..]).join)
puts 'edited CLAUDE.md'
p = 'DELETED-WARNINGS.md'
s = File.read(p)
s = rep(s, "  match inheriting its equation's uncovered set; six modules carry a pragma.\n",
        "  match inheriting its equation's uncovered set; five modules carry a pragma.\n", 'record')
File.write(p, s)
puts 'edited DELETED-WARNINGS.md'
p = '/home/anon/.claude/projects/-home-anon-repos-robinbb-ghc-condensed/memory/pmcheck-limit-error.md'
s = File.read(p)
para = "Follow-up (2026-12-09, evening, user's request): Coercion/Opt's pragma dropped by splitting opt_trans_rule's seventeen equations into five top-level functions in rule order, each falling through to the next (`tools/edit-copt.rb`; push, zap, eta, forall, axiom; the assertion equation delegates; the Note's prose keeps the old name); as one function 50,000 models and 6.74 GB, apart it passes at 100 with 0.21 GB (the throttled cost was 0.22). Two compiler modules keep a pragma (Pmc/Solver/Types 20,000, Iface/Type 50,000). The haddock.compiler metric is `collect_stats('bytes allocated', 10, static_stats_file='ghc.t')`: the cumulative heap allocation of one haddock process over the whole compiler, not residency."
s = rep(s, "\n**Why:**", "\n" + wrap(para) + "\n\n**Why:**", 'memory')
File.write(p, s)
puts 'edited memory'
