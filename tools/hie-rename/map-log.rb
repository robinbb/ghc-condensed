#!/usr/bin/env ruby
# frozen_string_literal: true
#
# Map the GHC-63397 sites of a testsuite log (paths relative to a test's
# run directory) back to source files under the failing tests' directories.
#
#   map-log.rb TEST.log FAILING-TESTS > SITES
fails = File.readlines(ARGV[1]).map(&:strip).reject(&:empty?).select { |l| l.include?('/') }
dirs = fails.map { |t| File.dirname(t) }.uniq
dirs += dirs.map { |d| File.dirname(d) } # nofib names carry the program
files = {}
out = Hash.new { |h, k| h[k] = [] }
unmapped = Hash.new(0)
log = File.binread(ARGV[0]).force_encoding('UTF-8').scrub.lines
log.each_with_index do |l, i|
  next unless l =~ /(\S+?\.(?:hs|lhs|hsc|y|x)):(\d+):(\d+): error: \[GHC-63397\]/
  rel, ln, col = $1, $2, $3
  name = log[i + 1, 3].join[/binding for ‘(.*?)’/, 1]
  rel = rel.sub(%r{\A.*/test spaces/}, '').sub(%r{\A/tmp/ghctest-[^/]+/}, '')
  cands = (files[rel] ||= dirs.map { |d| File.join(d, rel) }.select { |p| File.file?(p) }.uniq)
  cands = [rel] if cands.empty? && File.file?(rel)
  if cands.size == 1
    out[cands[0]] << [ln.to_i, col.to_i, name]
  else
    unmapped[rel] += 1
  end
end
out.each { |f, s| s.uniq.each { |ln, col, n| puts [File.expand_path(f), ln, col, n].join("\t") } }
unmapped.each { |r, n| warn "unmapped #{r} #{n}" }
