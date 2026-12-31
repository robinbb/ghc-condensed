#!/usr/bin/env ruby
# frozen_string_literal: true
#
# The sites of some warning flags in the test roots, without a testsuite
# run and before the flags are deleted: with the still-flagged built
# compiler, typecheck (-fno-code) every source of testsuite/tests, nofib
# and libraries/*/tests from its own directory, with the flags its all.T
# names for a test of that name and the given flags forced on under -w,
# and collect the diagnostics of the given codes. A module whose OPTIONS
# pragma names one of the flags, or says -w, is typechecked
# through a mirror of its directory with that mention dropped, since a
# pragma overrides the command line (a -w pragma hid five sites of
# -Wmissing-methods). One file at a time: a source that needs a sibling
# the all.T flags do not name, a parse error or a missing module hides a
# file (OUTDIR/failures.txt counts them), so the run finds the rest.
#
#   ruby build-warnings/sweep.rb --flag FLAG... --code NNNNN... \
#       GHC REPO OUTDIR [--jobs N] [--only REGEX]
#
# --only keeps the tasks whose label (a source's path) matches.
#
# For example, before deleting -Wdodgy-exports and -Wduplicate-exports:
#   --flag dodgy-exports --flag duplicate-exports \
#   --code 75356 --code 64649 --code 09224 --code 47854 --code 51876 \
#   --code 34992 --code 31584
#
# Writes OUTDIR/sites.txt (path:line:col, code, the task that showed it;
# repo-relative, deduped), OUTDIR/failures.txt (tasks that did not
# typecheck, first error line) and OUTDIR/summary.txt; each task's output
# is under OUTDIR/o/.
require 'open3'
require 'fileutils'
require 'optparse'
require 'shellwords'

flags = []
codes = []
jobs = 24
hie = false
only = nil
OptionParser.new do |o|
  o.on('--flag F') { |f| flags << f }
  o.on('--code C') { |c| codes << c }
  o.on('--jobs N', Integer) { |n| jobs = n }
  o.on('--only R') { |r| only = Regexp.new(r) }
  o.on('--hie') { hie = true } # write a HIE file per module into the task directory
end.parse!(ARGV)
ghc, repo, out = ARGV.map { |a| File.expand_path(a) }
abort 'sweep.rb --flag F... --code C... GHC REPO OUTDIR [--jobs N]' unless ghc && repo && out && !flags.empty? && !codes.empty?
FileUtils.mkdir_p(out)
alt = flags.join('|')
HIDE = /(?<=\s|^)(?:-W(?:no-|error=|warn=|no-error=)?(?:#{alt})|-w)(?=\s|#|$)/
CODE = /\A(\S+?):(\d+):(\d+)(?:-\d+)?: (?:warning|error): \[GHC-(#{codes.join('|')})\]/
DROP = /\A-(O\d?|rtsopts|threaded|fllvm|with-rtsopts.*|funbox-strict-fields|v0|c|o|fforce-recomp|fno-code|ddump-.*|dsuppress-.*|haddock|prof|fprof-.*|dynamic|static|shared|fPIC|no-link|outputdir|hidir|odir|osuf|hisuf|package-db|hide-all-packages|fplugin.*|W(?:no-|error=|warn=|no-error=)?(?:#{alt})|w|Werror|Wall|Wextra|W)\z/
FORCED = ['-w'] + flags.map { |f| "-W#{f}" }

tasks = [] # [cwd, argv, label]

Dir.glob(File.join(repo, 'nofib', '**', 'all.T')).sort.each do |t|
  dir = File.dirname(t)
  text = File.read(t)
  m = text.match(/^\s*\[\s*'([^']*)'(?:\s*,\s*'([^']*)')?\s*\]\s*\)\s*$/)
  if m && m[2]
    target, fl = m[1], m[2]
  else
    target, fl = 'Main', (m ? m[1] : '-w')
  end
  fl = fl.split.reject { |f| f =~ DROP }
  target = [target, "#{target}.hs", "#{target}.lhs", 'Main.hs', 'Main.lhs']
             .find { |c| File.file?(File.join(dir, c)) }
  next unless target
  depth = dir.sub("#{repo}/nofib/", '').count('/') + 1
  common = ('../' * depth) + 'nofib-common'
  tasks << [dir, ['--make', '-fno-code', '-fforce-recomp', "-i#{common}", '-I..', *fl, *FORCED, target], t]
end

def allt_flags(dir)
  t = File.join(dir, 'all.T')
  return {} unless File.file?(t)
  fl = {}
  File.read(t).scan(/test\(\s*'([^']+)'(.*?)\)\s*$/m) do |name, rest|
    m = rest.match(/\[\s*'([^']*)'\s*\]\s*\z/)
    next unless m
    fl[name] = m[1].split.reject { |f| f =~ DROP }
  end
  fl
end
roots = ['testsuite/tests'] + Dir.glob(File.join(repo, 'libraries/*/tests')).map { |d| d.sub("#{repo}/", '') }
by_dir = Hash.new { |h, k| h[k] = [] }
roots.each do |r|
  Dir.glob(File.join(repo, r, '**', '*.{hs,lhs}')).sort.each { |f| by_dir[File.dirname(f)] << f }
end
by_dir.each do |dir, files|
  fl = allt_flags(dir)
  files.each do |f|
    base = File.basename(f).sub(/\.l?hs\z/, '')
    extra = fl[base] || []
    rel = f.sub("#{repo}/", '')
    tasks << [dir, ['--make', '-fno-code', '-fforce-recomp', *extra, *FORCED, File.basename(f)], rel]
  end
end

def mirror_task(repo, out, src, rel, extra, tasks, i)
  mirror = File.join(out, 'mirror', i.to_s)
  # a used output directory: its links lead to the sources, and the write
  # below would follow one
  FileUtils.rm_rf(mirror)
  FileUtils.mkdir_p(mirror)
  Dir.children(File.dirname(src)).each do |c|
    next if c == File.basename(src)
    File.symlink(File.join(File.dirname(src), c), File.join(mirror, c)) unless File.exist?(File.join(mirror, c))
  end
  text = File.read(src).lines.map { |l| l =~ /OPTIONS/ ? l.gsub(HIDE, '') : l }.join
  File.write(File.join(mirror, File.basename(src)), text)
  tasks << [mirror, ['--make', '-fno-code', '-fforce-recomp', *extra, *FORCED, File.basename(src)], "mirror:#{rel}"]
end
pragma_files = `cd #{repo.shellescape} && rg -l 'OPTIONS[^#]*(#{alt}|-w([^-a-zA-Z0-9]|$))' nofib testsuite libraries/*/tests --glob '*.hs' --glob '*.lhs'`.split("\n")
pragma_files.each_with_index do |rel, i|
  dir = File.dirname(File.join(repo, rel))
  base = File.basename(rel).sub(/\.l?hs\z/, '')
  mirror_task(repo, out, File.join(repo, rel), rel, allt_flags(dir)[base] || [], tasks, i)
end
File.write(File.join(out, 'pragma-files.txt'), pragma_files.join("\n") + "\n")

tasks.select! { |_, _, label| label.match?(only) } if only
$stderr.puts "#{tasks.size} tasks (#{pragma_files.size} mirrors)"
queue = Queue.new
tasks.each { |t| queue << t }
results = Queue.new
workers = jobs.times.map do
  Thread.new do
    loop do
      task = begin
        queue.pop(true)
      rescue ThreadError
        nil
      end
      break unless task
      cwd, argv, label = task
      odir = File.join(out, 'o', label.gsub(%r{[^A-Za-z0-9_.-]}, '_'))
      FileUtils.mkdir_p(odir)
      o, s = Open3.capture2e('timeout', '300', ghc, *argv, *(hie ? ['-fwrite-ide-info'] : []), '-outputdir', odir, chdir: cwd)
      o = o.scrub
      File.write(File.join(odir, 'output.txt'), "cwd: #{cwd}\nlabel: #{label}\nstatus: #{s.exitstatus}\n#{o}")
      results << [cwd, label, o, s.exitstatus]
    end
  end
end
workers.each(&:join)

sites = {}
failures = []
parse_failures = 0
n = 0
until results.empty?
  cwd, label, o, status = results.pop
  n += 1
  lines = o.lines
  lines.each do |l|
    next unless l =~ CODE
    path, ln, col, code = Regexp.last_match[1..4]
    abs = File.expand_path(path, cwd)
    abs = File.realpath(abs) rescue abs
    if abs.start_with?(File.join(out, 'mirror'))
      abs = File.join(repo, File.dirname(label.sub('mirror:', '')), File.basename(abs))
      abs = File.realpath(abs) rescue abs
    end
    rel = abs.sub("#{File.realpath(repo)}/", '')
    sites[[rel, ln.to_i, col.to_i]] = [code, label]
  end
  if status != 0
    first = lines.grep(/error:/).first&.strip
    parse_failures += 1 if lines.any? { |l| l =~ /error: \[GHC-58481\]|parse error/ }
    failures << "#{label}: #{first}"
  end
end
File.open(File.join(out, 'sites.txt'), 'w') do |f|
  sites.sort.each { |k, (code, label)| f.puts "#{k[0]}:#{k[1]}:#{k[2]}\t#{code}\t#{label}" }
end
File.write(File.join(out, 'failures.txt'), failures.sort.join("\n") + "\n")
areas = Hash.new(0)
files = Hash.new { |h, k| h[k] = {} }
by_code = Hash.new(0)
sites.each do |(rel, _, _), (code, _)|
  a = rel.start_with?('nofib/') ? 'nofib' : rel.start_with?('testsuite/') ? 'testsuite' : rel.start_with?('libraries/') && rel.include?('/tests/') ? 'library tests' : 'tree'
  areas[a] += 1
  files[a][rel] = true
  by_code[code] += 1
end
summary = +"tasks #{n}; sites #{sites.size}; failures #{failures.size} (parse errors #{parse_failures})\n"
areas.sort.each { |a, c| summary << "#{a}: #{c} sites in #{files[a].size} files\n" }
by_code.sort.each { |c, k| summary << "GHC-#{c}: #{k}\n" }
File.write(File.join(out, 'summary.txt'), summary)
puts summary
