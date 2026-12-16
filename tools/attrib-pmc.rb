#!/usr/bin/env ruby
# frozen_string_literal: true
# The attribution of haddock.compiler's increase to this change, module by
# module: the scan (scan-alloc-oldnew.rb) measured HEAD's compiler and the
# new one on the current sources, which for the five restructured or
# pragma-carrying modules is not the baseline; here HEAD's compiler
# typechecks HEAD's versions of those five (git show), one-shot -fno-code
# with Hadrian's flags against the hi-new interfaces, and the scan's total
# is corrected with them.
require 'shellwords'
require 'open3'
require 'fileutils'
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
S = '/tmp/claude-1000/-home-anon-repos-robinbb-ghc-condensed/c9c7574b-bb60-4e65-9776-df418a6fa15a/scratchpad'
Dir.chdir(ROOT)
mods = %w[Core/Opt/ConstantFold CmmToAsm/X86/CodeGen Core/Coercion/Opt Iface/Type HsToCore/Pmc/Solver/Types]
args = Shellwords.split(File.read('_build-work/pmc-build-compiler.cmd').sub(/\A.*Command line: /, ''))
args.shift
flags = []
until args.empty?
  a = args.shift
  case a
  when '-dynamic-too', '-haddock' then next
  when '-o' then args.shift
  when /\A-O/ then next
  else flags << a
  end
end
flags.pop
libdir = File.join(ROOT, '_build-lateccs/stage1/lib')
sodir = Dir.glob(File.join(libdir, 'x86_64-linux-ghc-*')).first or abort 'no lib dir'
hidir = File.join(S, 'attrib-hi')
FileUtils.mkdir_p(hidir)
system('rsync', '-a', "#{File.join(S, 'hi-new')}/", "#{hidir}/") or abort 'rsync failed'
i = flags.index('-outputdir') or abort 'no -outputdir'
flags[i + 1] = hidir
snap = File.join(S, 'headghc')
env = { 'LD_LIBRARY_PATH' => "#{snap}:#{sodir}" }
table = ->(side) { File.readlines("_build-work/scan-alloc-#{side}.txt").to_h { |l| b, f = l.split(' ', 2); [f.strip, b.to_i] } }
old = table.call('old')
new = table.call('new')
common = old.keys & new.keys
total = common.sum { |k| new[k] - old[k] }
rows = []
mods.each do |m|
  path = "compiler/GHC/#{m}.hs"
  src = File.join(S, 'head-src', path)
  FileUtils.mkdir_p(File.dirname(src))
  File.write(src, `git show HEAD:#{path}`)
  o, s = Open3.capture2e(env, File.join(snap, 'ghc'), "-B#{libdir}", *flags, '-fno-code', '+RTS', '-s', '-RTS', src)
  bytes = o[/([0-9,]+) bytes allocated in the heap/, 1].to_s.delete(',').to_i
  note = s.success? ? '' : " (exit #{s.exitstatus}#{o.include?('GHC-61505') ? ', limit' : ''})"
  puts format('%-32s HEAD on HEAD %5.2f GB%s; HEAD on new %5.2f; new on new %5.2f; delta %+5.2f (the scan had %+5.2f)',
              m, bytes / 1e9, note, old[path] / 1e9, new[path] / 1e9, (new[path] - bytes) / 1e9, (new[path] - old[path]) / 1e9)
  rows << [path, bytes]
end
rest = total - rows.sum { |p, _| new[p] - old[p] }
five = rows.sum { |p, b| new[p] - b }
puts format('scan total %+.2f GB; the other %d modules %+.2f GB; the five against their HEAD sources %+.2f GB; this change on the compiler sources %+.2f GB',
            total / 1e9, common.size - rows.size, rest / 1e9, five / 1e9, (rest + five) / 1e9)
