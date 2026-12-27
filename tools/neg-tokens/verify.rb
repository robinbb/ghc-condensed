#!/usr/bin/env ruby
# frozen_string_literal: true
# Tests report.rb's prediction: typechecks every testsuite and nofib source
# with a unary minus without and with -XLexicalNegation, and compares the
# files that fail only with it against the predicted ones.
#   verify.rb GHC ROWS SITES NEGATE_IMPORTS OUT [JOBS]      (from the repo root)
require 'open3'
require 'tmpdir'
require 'timeout'
ghc, rows, sites, imports, out, jobs = ARGV
ghc = File.expand_path(ghc)
root = Dir.pwd
files = File.readlines(rows, chomp: true).map { |l| l.split("\t") }
            .select { |r| r[0] == 'FILE' && r[3].to_i.positive? }.map { |r| r[1] }
            .grep(%r{\A(testsuite|nofib)/.*\.l?hs\z})
site = Hash.new { |h, k| h[k] = [] }
File.readlines(sites, chomp: true).each { |l| r = l.split("\t"); site[r[1]] << r[4] }
imp = File.readlines(imports, chomp: true).to_h { |f| [f, true] }
q = Queue.new
files.each { |f| q << f }
res = Queue.new
(jobs || 24).to_i.times.map do
  Thread.new do
    while (f = (q.pop(true) rescue nil))
      Dir.mktmpdir do |t|
        run = lambda do |*x|
          Open3.capture2e('timeout', '40', ghc, '--make', '-fno-code', '-w', '-fkeep-going',
                          '-outputdir', t, *x, File.basename(f), chdir: File.dirname(f))
        end
        extra = []
        o1, s1 = run.()
        # an unused -package is an error here, so only a file that needs one gets it
        if !s1.success? && o1 =~ /hidden package/
          extra = o1.scan(/member of the hidden package\s+\W?([a-z][\w-]*?)-\d/).flatten.uniq.flat_map { |p| ['-package', p] }
          _, s1 = run.(*extra)
        end
        o2, s2 = s1.success? ? run.(*extra, '-XLexicalNegation') : ['', s1]
        own = o2.lines.grep(/\A(\S+?):\d+:\d+.*error/).select { |l| File.basename(l[/\A(\S+?):/, 1]) == File.basename(f) }
        res << [f, s1.success?, s2.success?, own.map { |l| l[/GHC-\d+/] }.uniq, o2]
      end
    end
  end
end.each(&:join)
all = []
all << res.pop until res.empty?
ok = all.select { |r| r[1] }
puts "#{files.size} files, #{ok.size} typecheck alone without the flag"
loud = ->(f) { !(site[f] & %w[arg section loose app]).empty? }
newly = ok.select { |r| !r[2] && !r[3].empty? }
via = ok.select { |r| !r[2] && r[3].empty? }
puts "fail with it: #{newly.size} by an error of their own, #{via.size} through an imported module"
pred = ok.select { |r| loud.(r[0]) || imp[r[0]] }.map(&:first)
puts "predicted: #{pred.size}; both: #{(pred & newly.map(&:first)).size}"
puts "failed, not predicted:"
newly.reject { |r| pred.include?(r[0]) }.each { |r| puts "  #{r[0]} #{r[3].join(' ')}" }
puts "predicted, did not fail:"
(pred - newly.map(&:first) - via.map(&:first)).each { |f| puts "  #{f} #{site[f].uniq.join(' ')}#{' negate-import' if imp[f]}" }
puts "codes: #{newly.flat_map { |r| r[3] }.tally.inspect}"
File.write(out, newly.map { |r| "=== #{r[0]}\n#{r[4]}" }.join)
Dir.chdir(root)
