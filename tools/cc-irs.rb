#!/usr/bin/env ruby
# frozen_string_literal: true
# The cheap check for the incomplete-record-selectors removal: the edited
# compiler modules (those whose edits change no type) copied into a scratch
# home unit and typechecked against the built ghc package.
require 'fileutils'
R = File.expand_path('..', __dir__)
D = File.join(R, '_build-work', 'cc-irs')
MODS = %w[GHC/Unit/Module/Deps.hs GHC/Tc/Instance/Class.hs GHC/HsToCore/Pmc.hs
          GHC/HsToCore/Expr.hs GHC/HsToCore/Errors/Ppr.hs GHC/Tc/Errors/Ppr.hs
          GHC/Runtime/Heap/Inspect.hs]
FileUtils.rm_rf(D)
FileUtils.mkdir_p(D)
set = MODS.map { |m| m.sub('.hs', '').tr('/', '.') }
MODS.each do |m|
  src = File.read(File.join(R, 'compiler', m))
  src = src.gsub(/^import\s+\{-# SOURCE #-\}\s+(qualified\s+)?(\S+)/) do
    q, mod = Regexp.last_match(1), Regexp.last_match(2)
    if set.include?(mod)
      boot = File.join(R, 'compiler', mod.tr('.', '/') + '.hs-boot')
      dst = File.join(D, mod.tr('.', '/') + '.hs-boot')
      FileUtils.mkdir_p(File.dirname(dst))
      FileUtils.cp(boot, dst) unless File.exist?(dst)
      Regexp.last_match(0)
    else
      "import #{q}#{mod}"
    end
  end
  dst = File.join(D, m)
  FileUtils.mkdir_p(File.dirname(dst))
  File.write(dst, src)
end
files = Dir.glob(File.join(D, '**', '*.hs'))
cmd = [File.join(R, '_build-lateccs/stage1/bin/ghc'), '--make', '-fno-code', '-package', 'ghc', '-XGHC2024',
       '-Wall', '-Wno-name-shadowing', "-i#{D}", "-I#{R}/compiler", "-I#{R}/rts/include",
       "-I#{R}/_build-lateccs/stage1/compiler/build", "-I#{R}/_build-lateccs/stage1/rts/build/include",
       '-outputdir', File.join(D, 'out'), *files]
ok = system(*cmd, out: File.join(R, '_build-work', 'cc-irs.log'), err: [:child, :out])
puts(ok ? 'cheap check: ok' : 'cheap check: FAILED')
puts File.read(File.join(R, '_build-work', 'cc-irs.log')).lines.reject { |l| l.start_with?('[') }.join
