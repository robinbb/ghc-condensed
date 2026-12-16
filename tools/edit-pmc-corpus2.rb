#!/usr/bin/env ruby
# frozen_string_literal: true
# ShellCheck's bashism (ShellSupport.hs, where-bound in kludge, 45
# equations) is cut into sequential groups of K equations, bashism1,
# bashism2, ..., each ending in a fall-through to the next and the last
# keeping the catch-all: the first-match order is exactly the original's,
# and the pattern-match checker's chain is bounded per group (the whole
# needed 200,000 models and 12.6 GB). purescript's Entailment gets a
# pragma for the 50,000 models its forClassName needs. The manifest notes
# both. Exact-string edits; aborts on a miss.
#   edit-pmc-corpus2.rb K
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
Dir.chdir(ROOT)
k = (ARGV[0] || 15).to_i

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

def note(src, name, text)
  start = src.index("- name: #{name}\n") or abort "manifest: no entry #{name}"
  stop = src.index("\n- name: ", start + 1)
  stop = stop ? stop + 1 : src.size
  entry = src[start...stop]
  entry2 = if entry.include?("  patched: >-\n")
             entry.rstrip + "\n    Later hunk: #{text}\n"
           else
             entry.rstrip + "\n  patched: >-\n    deliberate exception to the no-modification rule: #{text}\n"
           end
  src[0...start] + entry2 + src[stop..]
end

# ---- ShellCheck --------------------------------------------------------------
edit('external-packages/shellcheck/src/ShellCheck/Checks/ShellSupport.hs') do |src, path|
  lines = src.lines
  first = lines.index { |l| l.start_with?('    bashism (T_ProcSub id _ _)') } or abort "#{path}: no first equation"
  last = lines.index { |l| l == "    bashism _ = return ()\n" } or abort "#{path}: no catch-all"
  heads = (first..last).select { |i| lines[i] =~ /\A    bashism\b/ }
  others = lines.each_index.select { |i| lines[i] =~ /\bbashism\b/ && lines[i] !~ /\A\s*--/ && !heads.include?(i) }
  abort "#{path}: bashism also at lines #{others.map { |i| i + 1 }.inspect}" unless others == [lines.index { |l| l == "  kludge params = bashism\n" }]
  groups = heads.each_slice(k).to_a
  out = []
  lines.each_with_index do |l, i|
    if l == "  kludge params = bashism\n"
      out << "  -- bashism's equations are in #{groups.size} groups tried in order, each\n" \
             "  -- falling through to the next: the pattern-match checker's chain over\n" \
             "  -- the whole table needed more models than -fmax-pmcheck-models allows,\n" \
             "  -- an error in this compiler.\n"
      out << "  kludge params = bashism1\n"
      next
    end
    if (g = groups.index { |grp| grp.include?(i) })
      out << "    bashism#{g} t = bashism#{g + 1} t\n\n" if groups[g].first == i && g > 0
      out << l.sub(/\A    bashism\b/, "    bashism#{g + 1}")
    else
      out << l
    end
  end
  out.join
end

# ---- purescript --------------------------------------------------------------
edit('external-packages/projects/purescript/purescript/src/Language/PureScript/TypeChecker/Entailment.hs') do |src, path|
  old = "module Language.PureScript.TypeChecker.Entailment\n"
  new = <<-'EOS' + old
-- The pattern-match checker needs about 50,000 models for forClassName, a
-- chain of equations with a pattern guard each. A match over
-- -fmax-pmcheck-models is an error in this compiler (the default is
-- 10,000), so the module raises the limit to what was measured.
{-# OPTIONS_GHC -fmax-pmcheck-models=50000 #-}
  EOS
  replace_once(src, old, new, path)
end

# ---- manifest ----------------------------------------------------------------
edit('external-packages/manifest.yaml') do |src, _path|
  src = note(src, 'purescript', 'a match over -fmax-pmcheck-models is an error in this compiler, so Language.PureScript.TypeChecker.Entailment raises the limit to 50,000 with an OPTIONS_GHC pragma for forClassName')
  replace_once(src, "bashism compares the string literals of five patterns in guards, which the checker expanded per character\n",
               "bashism compares the string literals of five patterns in guards, which the checker expanded per character, and its equations are in groups of #{k} tried in order, each falling through to the next\n", 'manifest')
end
