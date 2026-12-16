#!/usr/bin/env ruby
# frozen_string_literal: true
# The testsuite's sites of -Wunused-packages, with the current compiler
# (the flag still a warning): every all.T test whose flags name a
# package (-package, -package-id, -package=) is compiled with --make
# -fno-code and the flag forced, from its directory, with the flags its
# all.T names; every .bkp of the backpack tests runs under --backpack
# the same way. A test whose package cannot be found (a plugin or a
# test-local package the Makefile builds first) is listed as skipped.
#   tests-unused-pkgs.rb GHC OUTDIR [JOBS]
require 'open3'
require 'fileutils'
ghc, out, jobs = ARGV
jobs = (jobs || 24).to_i
R = '/home/anon/repos/robinbb/ghc-condensed'
FileUtils.mkdir_p(out)
PKG = /-package(?:-id)?[ =]([^\s'"]+)/
DROP = /\A-(O\d?|rtsopts|threaded|fllvm|with-rtsopts.*|v0|c|o|fforce-recomp|fno-code|haddock|prof|fprof-.*|dynamic|static|shared|fPIC|no-link|outputdir|hidir|odir|Werror|Werror=.*|fplugin.*)\z/
tasks = []
Dir.glob([File.join(R, 'testsuite/tests/**/all.T'), File.join(R, 'libraries/*/tests/**/all.T')]).sort.each do |t|
  dir = File.dirname(t)
  File.read(t).scan(/test\(\s*'([^']+)'(.*?)\)\s*$/m) do |name, rest|
    next unless rest =~ PKG
    kind = rest[/,\s*(\w+)\s*,\s*\[/, 1] || '?'
    args = rest.scan(/'([^']*)'/).flatten
    list = rest[/\[\s*((?:'[^']*'\s*,?\s*)+)\]\s*\z/, 1]
    items = list ? list.scan(/'([^']*)'/).flatten : []
    files = []
    flags = []
    if items.size >= 2 && items[0] !~ /\A-/
      files = items[0].split
      flags = items[1].split
    elsif items.size == 1
      flags = items[0].split
      files = ["#{name}.hs", "#{name}.lhs"].select { |f| File.file?(File.join(dir, f)) }.first(1)
    end
    flags = flags.reject { |f| f =~ DROP }
    if kind =~ /ghci/ || files.empty?
      tasks << [dir, name, kind, nil, flags, args]
    else
      tasks << [dir, name, kind, files, flags, args]
    end
  end
end
Dir.glob(File.join(R, 'testsuite/tests/backpack/**/*.bkp')).sort.each do |b|
  tasks << [File.dirname(b), File.basename(b, '.bkp'), 'backpack', [File.basename(b)], [], []]
end
$stderr.puts "#{tasks.size} tasks"
queue = Queue.new
tasks.each_with_index { |t, i| queue << [i, t] }
results = Queue.new
workers = jobs.times.map do
  Thread.new do
    loop do
      i, (dir, name, kind, files, flags, args) = queue.pop(true) rescue break
      if files.nil?
        results << [name, kind, 'hand', "flags: #{flags.join(' ')}"]
        next
      end
      od = File.join(out, 'o', i.to_s)
      FileUtils.mkdir_p(od)
      argv = if kind == 'backpack'
               [ghc, '--backpack', '-Wunused-packages', '-outputdir', od, *files]
             else
               [ghc, '--make', '-fno-code', '-fforce-recomp', '-Wunused-packages', '-outputdir', od, *flags, *files]
             end
      o, e, s = Open3.capture3(*argv, chdir: dir)
      text = o + e
      if text.include?('GHC-42258')
        pk = text.scan(/^\s+- (\S+) \(exposed by flag/).flatten
        results << [name, kind, 'site', pk.join(' ')]
      elsif text =~ /unknown package|cannot satisfy -package|could not find module.*plugin/i || !s.success? && text =~ /(?:unknown|cannot satisfy)/
        results << [name, kind, 'skipped', text.lines.grep(/unknown|satisfy/).first.to_s.strip[0, 120]]
      elsif !s.success?
        results << [name, kind, 'failed', text.lines.grep(/error/).first.to_s.strip[0, 120]]
      else
        results << [name, kind, 'ok', '']
      end
    end
  end
end
workers.each(&:join)
rows = []
rows << results.pop until results.empty?
rows.sort_by! { |r| [%w[site hand skipped failed ok].index(r[2]), r[0]] }
File.write(File.join(out, 'results.txt'), rows.map { |r| r.join("\t") }.join("\n") + "\n")
rows.each { |r| puts r.join("\t") unless r[2] == 'ok' }
puts rows.group_by { |r| r[2] }.map { |k, v| "#{k}: #{v.size}" }.join(', ')
