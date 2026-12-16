#!/usr/bin/env ruby
# frozen_string_literal: true
# GHC.Core.Coercion.Opt without its -fmax-pmcheck-models pragma: the
# seventeen equations of opt_trans_rule become five top-level functions in
# the same order, each falling through to the next (every alternative's
# guards multiplied the uncovered set the later equations inherited; a
# top-level function starts from one), every rule verbatim. Exact edits;
# aborts on a miss.
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
Dir.chdir(ROOT)
path = 'compiler/GHC/Core/Coercion/Opt.hs'
src = File.read(path)
pragma = src[/^-- The pattern-match checker needs about 50000 models.*?\{-# OPTIONS_GHC -fmax-pmcheck-models=50000 #-\}\n/m] or abort 'no pragma block'
src = src.sub(pragma, '')
abort 'pragma still there' if src.include?('fmax-pmcheck-models')
lines = src.lines
def find(lines, text, from = 0)
  i = (from...lines.size).find { |k| lines[k] == text } or abort "not found: #{text.inspect}"
  i
end
sig = ' :: HasDebugCallStack => OptCoercionOpts -> InScopeSet -> NormalNonIdCo -> NormalNonIdCo -> Maybe NormalCo'
# the header comment and the delegating equation after the assertion
h = find(lines, "-- Optimize coercions with a top-level use of transitivity.\n")
abort 'signature' unless lines[h + 1] == "opt_trans_rule#{sig}\n"
lines[h] = "-- Optimize coercions with a top-level use of transitivity. The rules are\n" \
           "-- tried in order, in five functions each falling through to the next:\n" \
           "-- as one function they needed 50,000 models from the pattern-match\n" \
           "-- checker (an error over -fmax-pmcheck-models in this compiler, whose\n" \
           "-- default is 10,000), since every alternative's guards multiply the\n" \
           "-- uncovered set the later equations inherit; a top-level function\n" \
           "-- starts from one.\n"
a = find(lines, "  = panic \"opt_trans_rule\"  -- This entire equation is purely assertion checking\n", h)
lines[a] += "\nopt_trans_rule opts is in_co1 in_co2 = opt_trans_rule_push opts is in_co1 in_co2\n\n" \
            "-- Push transitivity through matching destructors, instantiations and\n" \
            "-- universal coercions.\n" \
            "opt_trans_rule_push#{sig}\n"
# the group boundaries: [the comment line that opens the next group, the
# previous group's name, the new group's name, the new group's comment]
groups = [
  ["-- Collapse a transitive composition involving a zapped coercion.\n", 'push', 'zap',
   "-- Collapse a zapped composition, then push transitivity through matching\n-- top-level constructors.\n"],
  ["-- Eta rules\n", 'zap', 'eta', nil],
  ["-- Push transitivity inside forall\n", 'eta', 'forall', nil],
  ["-- Push transitivity inside axioms\n", 'forall', 'axiom', "-- Push transitivity inside axioms, then the identity rule.\n"]
]
names = %w[push zap eta forall axiom]
bounds = groups.map { |c, *_| find(lines, c, a) }
# the forall comment appears twice (types, coercions): the first is the boundary
abort 'group order' unless bounds == bounds.sort
# rename the equations of each group, from the end so indices hold
ranges = bounds + [lines.size]
names.each_with_index do |n, k|
  from = k.zero? ? a + 1 : bounds[k - 1]
  to = ranges[k]
  (from...to).each do |i|
    lines[i] = lines[i].sub(/\Aopt_trans_rule (?=[_a-z])/) { "opt_trans_rule_#{n} " } if lines[i].start_with?('opt_trans_rule ')
  end
end
groups.reverse_each.with_index do |(comment, prev, new, newcomment), _|
  i = find(lines, comment, a)
  fall = "opt_trans_rule_#{prev} opts is in_co1 in_co2 = opt_trans_rule_#{new} opts is in_co1 in_co2\n\n"
  head = newcomment ? "#{newcomment}opt_trans_rule_#{new}#{sig}\n" : "#{comment}opt_trans_rule_#{new}#{sig}\n"
  lines[i] = newcomment ? fall + head + comment : fall + head
end
File.write(path, lines.join)
out = File.read(path)
%w[push zap eta forall axiom].each do |n|
  c = out.scan(/^opt_trans_rule_#{n} /).size
  puts "opt_trans_rule_#{n}: #{c} equations"
end
abort 'an equation kept the old name' unless out.scan(/^opt_trans_rule /).size == 2
puts "edited #{path}"
