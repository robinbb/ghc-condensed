#!/usr/bin/env ruby
# frozen_string_literal: true
# make-wrap-root-upk.rb REAL_ROOT WRAP_ROOT
# A fake hadrian build root whose stage1/bin/ghc runs the real compiler
# with `-Wwarn -Wunused-packages` appended, so that the corpus builds in
# warning mode: an unused package is reported (the message names the
# home unit) and nothing fails for it, whatever a package's own
# -Werror or -Wno-unused-packages says. Other tools and lib are
# symlinks to the real root, so check.rb gives the root its own dist.
require 'fileutils'
require 'rbconfig'
real_root, wrap = ARGV
abort 'usage: make-wrap-root-upk.rb REAL_ROOT WRAP_ROOT' unless wrap
real_bin = File.expand_path(File.join(real_root, 'stage1', 'bin'))
abort "no compiler at #{real_bin}/ghc" unless File.executable?(File.join(real_bin, 'ghc'))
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
# Measurement wrapper written by make-wrap-root-upk.rb: the real compiler
# with -Wwarn -Wunused-packages appended (warning mode for the
# unused-package check, whatever the package says).
exec('#{File.join(real_bin, 'ghc')}', *ARGV, '-Wwarn', '-Wunused-packages')
RUBY2
ghc = File.join(bin, 'ghc')
File.write(ghc, script)
File.chmod(0o755, ghc)
puts "wrap root at #{wrap}: #{Dir.children(bin).size} tools"
