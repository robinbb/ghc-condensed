#!/usr/bin/env ruby
# frozen_string_literal: true
# The corpus modules the missing-methods strip touched, typechecked
# against the dist's package database with every package exposed (the
# main root's plan is stale after a --only run), the flag forced on the
# still-flagged compiler. Each package's output is written in the shape
# of a sweep task under _build-work/sweep-corpus/o/, for fill-mm.rb.
# Run inside nix develop from the repository root.
require 'open3'
require 'fileutils'
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
Dir.chdir(ROOT)
GHC = File.join(ROOT, '_build-lateccs/stage1/bin/ghc')
DIST = File.join(ROOT, 'external-packages/dist/cd0fd4dd600e')
DB = Dir.glob(File.join(DIST, 'packagedb', 'ghc-*')).first or abort 'no db'
BUILD = Dir.glob(File.join(DIST, 'build', '*', 'ghc-*')).first or abort 'no build dir'
OUT = File.join(ROOT, '_build-work', 'sweep-corpus', 'o')
jobs = [
  ['missingh', 'src', %w[src/Data/Hash/MD5/Zord64_HARD.hs src/Data/Hash/MD5.hs]],
  ['skylighting/skylighting-core', 'src', %w[src/Skylighting/Tokenizer.hs]],
  ['vendored/turtle', 'src', %w[src/Turtle/Pattern.hs src/Turtle/Shell.hs]],
  ['servant/servant', 'src', %w[src/Servant/Links.hs]],
  ['servant/servant-client-core', 'src', %w[src/Servant/Client/Core/HasClient.hs]],
  ['vendored/Crypto', nil, nil],
]
jobs.each do |pkg, src, files|
  dir = File.join(ROOT, 'external-packages', pkg)
  cabal = Dir.glob(File.join(dir, '*.cabal')).first or abort "no cabal file in #{pkg}"
  name = File.basename(cabal, '.cabal')
  if src.nil?
    src = File.read(cabal)[/hs-source-dirs:\s*(\S+)/i, 1] || '.'
    files = Dir.glob(File.join(dir, src, '**', '*.hs')).map { |f| f.sub("#{dir}/", '') }
  end
  autogen = Dir.glob(File.join(BUILD, "#{name}-*", 'build', 'autogen')).first ||
            Dir.glob(File.join(BUILD, "#{name}-*", 'build', '**', 'autogen')).first
  args = ['-fno-code', '-w', '-Wmissing-methods', '-fdiagnostics-color=never', '-fno-diagnostics-show-caret',
          '-package-db', DB, "-i#{src}", '-outputdir', File.join(ROOT, '_build-work', 'tc-direct-o')]
  macros = autogen && File.join(autogen, 'cabal_macros.h')
  args += ["-I#{autogen}", '-optP-include', "-optP#{macros}"] if macros && File.exist?(macros)
  out, st = Open3.capture2e(GHC, *args, *files, chdir: dir)
  od = File.join(OUT, pkg.tr('/', '_'))
  FileUtils.mkdir_p(od)
  File.write(File.join(od, 'output.txt'), "cwd: #{dir}\nlabel: external-packages/#{pkg}/#{files.first}\nstatus: #{st.exitstatus}\n" + out)
  puts "=== #{pkg} (#{files.size} files, macros #{macros && File.exist?(macros) ? 'yes' : 'no'}): status #{st.exitstatus}"
  blocks = out.scan(/^(\S+:\d+:\d+: (?:warning|error): \[GHC-\d+\].*\n(?:^ +.*\n)*)/).flatten
  blocks.each do |b|
    if b =~ /GHC-06201|GHC-08585/
      puts b
    else
      puts "  other: #{b.lines.first.chomp}"
    end
  end
end
