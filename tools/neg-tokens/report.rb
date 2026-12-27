#!/usr/bin/env ruby
# frozen_string_literal: true
# Summarises scan.rb's rows: the sites LexicalNegation would read otherwise,
# per area and class, the op sites cut down to operators that bind tighter
# than the minus, and the modules whose explicit import of negate only a
# negated literal uses.
#   report.rb ROWS SITES_OUT      (from the repo root)
rows_file, sites_out = ARGV
abort 'report.rb ROWS SITES_OUT' unless sites_out
rows = File.readlines(rows_file, chomp: true).map { |l| l.split("\t", -1) }
LOW = %w[+ - && || == /= < > <= >= : ++ $ $! <$> <$ $> <*> *> <* >>= >> =<< .|. xor <> <|> & seq ? @?= === elem notElem :| =~ ~= ...].freeze
AREA = lambda do |f|
  case f
  when %r{\A(compiler|ghc)/} then 'compiler'
  when %r{\A_build-lateccs/} then 'generated (tree)'
  when %r{\Aexternal-packages/dist/} then 'generated (corpus)'
  when %r{\Alibraries/Win32/} then 'Win32 (not built)'
  when %r{\Alibraries/.*/(tests?|benchmarks?|bench|cabal-testsuite)/} then 'library tests'
  when %r{\Alibraries/} then 'libraries'
  when %r{\Autils/} then 'utils'
  when %r{\Anofib/} then 'nofib'
  when %r{\Atestsuite/} then 'testsuite'
  when %r{\Ahadrian/} then 'hadrian (bootstrap)'
  when %r{\Aexternal-packages/haskell-src-exts/tests/} then 'corpus fixtures'
  when %r{\Aexternal-packages/} then 'corpus'
  else 'other'
  end
end
sites = rows.select { |r| r[0] == 'SITE' }
sites.reject! { |r| r[4] == 'loose' && r[6] =~ /\Ainfix[lr]?\b/ }
low, sites = sites.partition { |r| r[4] == 'op' && LOW.include?(r[5]) }
puts "#{low.size} op sites at precedence 6 or below dropped"
SAME = %w[* / % quot rem].freeze
sites.each { |r| r[4] = SAME.include?(r[5]) ? 'op=' : 'op!' if r[4] == 'op' }
classes = %w[arg section loose app op! op=]
areas = sites.group_by { |r| AREA.(r[1]) }
puts format('%-20s', 'area') + classes.map { |c| c.rjust(9) }.join + '    files'
areas.sort_by { |_, s| -s.size }.each do |a, s|
  puts format('%-20s', a) + classes.map { |c| s.count { |r| r[4] == c }.to_s.rjust(9) }.join + s.map { |r| r[1] }.uniq.size.to_s.rjust(9)
end
puts format('%-20s', 'total') + classes.map { |c| sites.count { |r| r[4] == c }.to_s.rjust(9) }.join + sites.map { |r| r[1] }.uniq.size.to_s.rjust(9)
File.write(sites_out, sites.map { |r| [AREA.(r[1]), *r[1..]].join("\t") }.sort.join("\n") + "\n")

# explicit imports of negate used by negated literals alone
info = rows.select { |r| r[0] == 'FILE' }
puts "\nunary minuses kept as they are: #{info.sum { |r| r[3].to_i } - rows.count { |r| r[0] == 'SITE' }}, of them negated literals #{info.sum { |r| r[4].to_i }}"
# a literal before an operator (`-1 * x`) is an op row, a literal of its own
oplit = rows.select { |r| r[0] == 'SITE' && r[4].start_with?('op') }.select do |r|
  l = (@lines ||= {})[r[1]] ||= File.binread(r[1]).force_encoding('UTF-8').scrub.lines
  l[r[2].to_i - 1].to_s[r[3].to_i - 1..].to_s =~ /\A-\d/
end.map { |r| r[1] }.tally
nonlit = Hash.new(0)
info.each { |r| r[4] = r[4].to_i + oplit.fetch(r[1], 0); nonlit[r[1]] = r[3].to_i - r[4] }
lit = info.select { |r| r[4].positive? }
hits = lit.filter_map do |r|
  f = r[1]
  t = File.binread(f).force_encoding('UTF-8').scrub.gsub(/\{-(?!#).*?-\}/m, ' ').gsub(/--+(?![!#$%&*+.\/<=>?@\\^|~:-]).*$/, '')
  imp = t.scan(/^\s*import\b[^\n]*(?:\n[ \t]+[^\n]*)*/)
  next unless imp.any? { |i| i !~ /hiding/ && i =~ /\bnegate\b/ }
  uses = (t.scan(/\bnegate\b/).size - imp.sum { |i| i.scan(/\bnegate\b/).size })
  [f, uses, nonlit[f], r[4].to_i]
end
# -0 and -0.0 keep their negate (Note [Negative zero] in GHC.Rename.Pat)
dead = hits.select { |f, u, n, _| u.zero? && n.zero? && File.binread(f) !~ /-0(?:\.0*)?(?![\w.])/n }
puts "files with an explicit negate import and a negated literal: #{hits.size}; with no other use of negate: #{dead.size}"
dead.group_by { |f, *| AREA.(f) }.each { |a, l| puts "  #{a}: #{l.size}" }
File.write(sites_out.sub(/\.tsv\z/, '-negate-imports.txt'), dead.map(&:first).sort.join("\n") + "\n")
