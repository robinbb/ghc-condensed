#!/usr/bin/env ruby
# frozen_string_literal: true
# dp-sites.rb LOGDIR: the dead-pragma warning sites (inline-rule-shadowing, rule-lhs-equalities, useless-specialisations, unusable-unpack-pragmas, redundant-strictness-flags) of the corpus
# measurement build, from the per-invocation logs the wrapper wrote (cwd,
# arguments, stderr). Prints repo-relative path:line:col, the code and
# the variable, one line per variable (the compiler reports every unused
# variable of an equation at the same position, so a position is not a
# site: the first version kept one name per position and missed 254),
# deduped and sorted; a summary by package directory at the end.
R = File.expand_path('..', __dir__)
logdir = File.expand_path(ARGV[0] || File.join(R, '_build-work', 'irs-logs'))
sites = {}
Dir.glob(File.join(logdir, '*.log')).each do |log|
  lines = File.read(log, encoding: 'UTF-8', invalid: :replace).lines
  cwd = lines[0].to_s.chomp
  text = lines.drop(3).join
  text.scan(/^(\S+?):(\d+):(\d+)(?:-\d+)?: warning: \[GHC-(95396|87502|53522|93315|38524|66582|40091|55666|71444)\] \[-W(?:inline-rule-shadowing|rule-lhs-equalities|useless-specialisations|unusable-unpack-pragmas|redundant-strictness-flags)\]\n\s+([^\n]*)/) do |path, l, c, code, field|
    full = File.expand_path(path, cwd)
    rel = full.start_with?(R + '/') ? full[(R.size + 1)..] : full
    sites["#{rel}:#{l}:#{c}\t#{field}"] = [code, field]   # several variables share a position
  end
end
by_pkg = Hash.new(0)
sites.keys.sort_by { |k| p, l, c = k.split(':'); [p, l.to_i, c.to_i] }.each do |k|
  code, field = sites[k]
  puts "#{k.split("\t").first}\t#{code}\t#{field}"
  pkg = k.sub(%r{^external-packages/}, '').sub(%r{^(projects/[^/]+/vendored/|vendored/)}, '\1').split('/').first(k.include?('/vendored/') ? 3 : 1).join('/')
  by_pkg[pkg] += 1
end
warn "#{sites.size} sites in #{sites.keys.map { |k| k.split(':').first }.uniq.size} files"
by_pkg.sort_by { |_, n| -n }.each { |p, n| warn format('%5d %s', n, p) }
