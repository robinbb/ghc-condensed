# oneshot-mlb.rb CMDLINE.txt SRCDIR HIDIR_LIVE OUT.txt [JOBS]
# One-shot typecheck of every module under SRCDIR with Hadrian's flags from
# one recorded command line (MonoLocalBinds on), reading the home package's
# interfaces from a copy of the live root's build directory, so a failing
# module does not hide its dependents' sites.
require 'shellwords'
require 'fileutils'
require 'open3'
cmd_file, srcdir, hidir_live, out, jobs = ARGV
jobs = (jobs || 20).to_i
line = File.read(cmd_file).sub(/\ACommand line: /, '').strip
# Hadrian prints "-flag value" pairs inside one pair of quotes
args = Shellwords.split(line).flat_map { |a| a =~ /\A(-[\w-]+) (\S.*)\z/ ? [$1, $2] : [a] }
ghc = args.shift
src_i = args.index { |a| a.end_with?('.hs') } or abort 'no source'
args.delete_at(src_i)
# drop the output, code-generation and haddock flags; typecheck only
drop1 = %w[-c -dynamic-too -static -haddock]
drop2 = %w[-o -outputdir]
clean = []
skip = false
args.each_with_index do |a, k|
  if skip then skip = false; next end
  if drop2.include?(a) then skip = true; next end
  next if drop1.include?(a)
  next if a =~ /\A-O\d?\z/
  clean << a
end
# +RTS ... -RTS stays as is
hidir = File.join(File.dirname(out), 'oneshot-hi-' + File.basename(srcdir))
FileUtils.rm_r(hidir) if File.directory?(hidir) && hidir.include?('oneshot-hi-') && !ENV['KEEP_HI']
FileUtils.mkdir_p(hidir)
Dir.glob("#{hidir_live}/**/*.hi").each do |f|
  dest = File.join(hidir, f.delete_prefix(hidir_live))
  FileUtils.mkdir_p(File.dirname(dest)); FileUtils.cp(f, dest)
end
autogen = File.join(hidir_live, 'autogen')
srcs = ENV['ONLY'] ? ENV['ONLY'].split : Dir.glob("#{srcdir}/**/*.hs").sort
if ENV['SIGS']
  clean.delete('-XMonoLocalBinds')
  clean.push('-XNoMonoLocalBinds', '-Wmissing-local-signatures')
end
puts "#{srcs.size} modules, #{Dir.glob("#{hidir}/**/*.hi").size} interfaces"
queue = Queue.new; srcs.each { |s| queue << s }
results = {}
mutex = Mutex.new
threads = jobs.times.map do
  Thread.new do
    while (s = (queue.pop(true) rescue nil))
      o, _st = Open3.capture2e(ghc, *clean, '-fno-code', '-c', '-hidir', hidir, '-i' + autogen, s)
      mutex.synchronize { results[s] = o }
    end
  end
end
threads.each(&:join)
File.open(out, 'w') do |f|
  results.sort.each { |s, o| f.puts "=== #{s}"; f.puts o }
end
errs = results.values.join.scan(/^(\S+\.hs):(\d+):(\d+): error: \[GHC-(\d+)\]/)
puts "#{errs.size} errors in #{errs.map(&:first).uniq.size} files"
errs.group_by { |e| e[3] }.each { |c, es| puts "  #{c}: #{es.size}" }
