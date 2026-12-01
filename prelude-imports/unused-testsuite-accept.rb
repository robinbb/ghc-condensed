#!/usr/bin/env ruby
# frozen_string_literal: true

# unused-testsuite-accept.rb TEST.log
#
# The failing tests of a testsuite run whose only difference from the
# expectation is about unused imports: every changed line of the diff is an
# unused-import diagnostic (GHC-66111, GHC-38856, the old -Wunused-imports
# warning text and its caret and hint lines), so the new output is right by
# construction and the test can take it with --test-accept. Prints the names,
# one per line, and the tests left over with their reasons on stderr.
DIAGNOSTIC_TESTS = %w[rn037 rn046 T13064 T14881 T24035b mod176 mod177 T1074 T11970A T5211 T7454 T8149 T10890_2
                      T25901_imp_unused_1 T25901_imp_unused_2 T25901_imp_unused_3 T25901_imp_unused_4
                      T10637 T17324 overloadedrecfldsfail06].freeze
lines = File.readlines(ARGV.fetch(0), chomp: true)
accept = []
others = Hash.new { |h, k| h[k] = [] }
block = []
IMPORT_LINE = /\[GHC-66111\]|\[GHC-38856\]|\[GHC-88907\]|-Wunused-imports|is redundant|except perhaps to import instances|To import instances alone|Werror=unused-imports|unnecessary in import of/
lines.each do |l|
  if (m = l.match(/\A\*\*\* unexpected failure for (\S+?)\((\w+)\)/))
    name = m[1]
    diff = block.select { |b| b =~ /\A[-+]/ && b !~ /\A(---|\+\+\+)/ }
    reason = block.find { |b| b =~ /Actual (stderr|stdout) output differs|Compile failed|Wrong exit code|bad exit|differs from expected/ } || block.last.to_s
    # the diff lines alone: parallel output can displace the "differs" line
    if diff.any?
      # a changed line is an import diagnostic, its caret, snippet or hint, or blank
      ok = diff.all? do |d|
        body = d[1..].strip
        body.empty? || body =~ IMPORT_LINE || body =~ /\A\|/ || body =~ /\A\d+ \|/ || body =~ /\A\^+\z/ || body =~ /\A\d+ \| import\b/
      end
# or the removed and added lines agree once positions are normalised:
# a deleted import line above shifts every later line number
unless ok
  norm = lambda do |d|
    d[1..].gsub(/:\d+:\d+(?:-\d+)?/, ':L:C').gsub(/\(\d+,\d+\)-\(\d+,\d+\)/, '(L,C)-(L,C)').gsub(/\(\d+,\d+\)/, '(L,C)')
         .gsub(/\A\s*\d+ \|/, 'N |').gsub(/\bline \d+\b/, 'line N').strip
  end
  # a blank line removed or added beside a shifted diagnostic is not a change
  minus = diff.select { |d| d.start_with?('-') }.reject { |d| d[1..].strip.empty? || d[1..].strip =~ IMPORT_LINE }.map(&norm).sort
  plus = diff.select { |d| d.start_with?('+') }.reject { |d| d[1..].strip.empty? || d[1..].strip =~ IMPORT_LINE }.map(&norm).sort
  ok = minus == plus
end
# a new import error belongs only in a test whose point is the diagnostic;
# elsewhere the import is trimmed instead
ok = false if ok && !DIAGNOSTIC_TESTS.include?(name) && diff.any? { |d| d.start_with?('+') && d =~ /\[GHC-66111\]|\[GHC-38856\]/ }
(ok ? accept : others[reason.to_s[0, 50]]) << name
    else
      others[reason.to_s[0, 50]] << name
    end
    block = []
  else
    block << l
    block = block.last(600)
  end
end
puts accept.uniq.join("\n")
warn "accept: #{accept.uniq.size}; others: #{others.values.flatten.uniq.size}"
others.sort_by { |_, v| -v.size }.first(6).each { |k, v| warn format('  %4d %s', v.uniq.size, k) }
