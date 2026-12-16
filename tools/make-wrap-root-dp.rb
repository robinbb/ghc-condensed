#!/usr/bin/env ruby
# frozen_string_literal: true
# make-wrap-root-irs.rb REAL_ROOT WRAP_ROOT LOGDIR
# A fake hadrian build root whose stage1/bin/ghc runs the real compiler
# with `-Wwarn -Winline-rule-shadowing -Wrule-lhs-equalities -Wuseless-specialisations -Wunusable-unpack-pragmas -Wredundant-strictness-flags` appended, so that the
# corpus builds in warning mode and every unused-type-pattern site is
# reported whatever the package's own flags say. Each invocation's
# working directory, arguments and stderr are written to a file under
# LOGDIR (the stderr also passes through), which attributes a site to
# its package directory. Other tools and lib are symlinks to the real
# root, so check.rb gives the root its own dist.
require 'fileutils'
require 'rbconfig'
real_root, wrap, logdir = ARGV
abort 'usage: make-wrap-root-irs.rb REAL_ROOT WRAP_ROOT LOGDIR' unless logdir
real_bin = File.expand_path(File.join(real_root, 'stage1', 'bin'))
abort "no compiler at #{real_bin}/ghc" unless File.executable?(File.join(real_bin, 'ghc'))
logdir = File.expand_path(logdir)
FileUtils.mkdir_p(logdir)
bin = File.join(wrap, 'stage1', 'bin')
FileUtils.mkdir_p(bin)
Dir.children(real_bin).each do |tool|
  next if tool == 'ghc'
  link = File.join(bin, tool)
  FileUtils.rm_f(link)
  File.symlink(File.join(real_bin, tool), link)
end
lib = File.join(wrap, 'stage1', 'lib')
FileUtils.rm_f(lib)
File.symlink(File.expand_path(File.join(real_root, 'stage1', 'lib')), lib)
script = <<-RUBY2
#!#{RbConfig.ruby}
# frozen_string_literal: true
# Measurement wrapper written by make-wrap-root-irs.rb: the real compiler
# with -Wwarn -Winline-rule-shadowing -Wrule-lhs-equalities -Wuseless-specialisations -Wunusable-unpack-pragmas -Wredundant-strictness-flags appended; the invocation's
# cwd, arguments and stderr go to a file under the log directory.
log = File.join('#{logdir}', "\#{Process.pid}-\#{Time.now.to_f}.log")
File.open(log, 'w') { |f| f.puts(Dir.pwd); f.puts(ARGV.join(' ')); f.puts('----') }
r, w = IO.pipe
pid = spawn('#{File.join(real_bin, 'ghc')}', *ARGV, '-Wwarn', '-Winline-rule-shadowing', '-Wrule-lhs-equalities', '-Wuseless-specialisations', '-Wunusable-unpack-pragmas', '-Wredundant-strictness-flags', err: w)
w.close
File.open(log, 'a') { |f| r.each_line { |l| $stderr.write(l); f.write(l) } }
Process.wait(pid)
exit($?.exitstatus || 1)
RUBY2
ghc = File.join(bin, 'ghc')
File.write(ghc, script)
File.chmod(0o755, ghc)
puts "wrap root at #{wrap}: #{Dir.children(bin).size} tools, logs under #{logdir}"
