#!/usr/bin/env ruby
# frozen_string_literal: true
# The flag's spellings out of the tree's cabal files (what Hadrian or the
# corpus compiles: the libraries, haddock, the ucd2haskell tool; not
# hadrian.cabal, bootstrap-compiled, nor Cabal's parser fixture), the
# strip's REMOVED_WARNINGS, and the corpus stripped as add.rb does (the
# manifest paths that are not in-tree, and the projects' vendored copies).
require 'yaml'
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
Dir.chdir(ROOT)
FLAG = /[ \t]*-(?:W|fwarn-)incomplete-record-updates\b/
files = %w[libraries/Cabal/Cabal/Cabal.cabal libraries/Cabal/Cabal-syntax/Cabal-syntax.cabal
           libraries/Cabal/Cabal-hooks/Cabal-hooks.cabal libraries/Cabal/cabal-install/cabal-install.cabal
           libraries/mtl/mtl.cabal libraries/stm/stm.cabal libraries/pretty/pretty.cabal
           libraries/ghc-internal/tools/ucd2haskell/ucd2haskell.cabal
           utils/haddock/haddock.cabal utils/haddock/haddock-library/haddock-library.cabal
           utils/haddock/haddock-api/haddock-api.cabal]
files.each do |f|
  lines = File.read(f).lines
  n = lines.count { |l| l.match?(FLAG) }
  abort "#{f}: #{n} lines" unless n == 1
  out = lines.flat_map do |l|
    next [l] unless l.match?(FLAG)
    l2 = l.sub(FLAG, '')
    l2.match?(/\A\s*\z/) ? [] : [l2]
  end
  File.write(f, out.join)
  puts "#{f}: stripped"
end
p = 'external-packages/lib/strip.rb'
s = File.read(p)
old = "                        missing-methods incomplete-record-selectors].freeze\n"
abort 'strip.rb: list' unless s.scan(old).size == 1
s = s.sub(old) { "                        missing-methods incomplete-record-selectors\n                        incomplete-record-updates].freeze\n" }
File.write(p, s)
puts 'strip.rb: flag listed'
require_relative '../external-packages/lib/strip'
m = YAML.load_file('external-packages/manifest.yaml')
pkgs = m.is_a?(Hash) ? m['packages'] : m
dirs = pkgs.reject { |e| e['source'] && e['source']['tree'] }.map { |e| File.join(ROOT, 'external-packages', e['path']) }.select { |d| Dir.exist?(d) }
dirs += Dir.glob(File.join(ROOT, 'external-packages', 'projects', '*', 'vendored', '*')).select { |d| File.directory?(d) }
changed = dirs.flat_map { |d| Strip.tree(d) }
puts "corpus: #{changed.size} file(s) stripped"
changed.each { |f| puts "  #{f.sub(ROOT + '/', '')}" }
