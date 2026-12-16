#!/usr/bin/env ruby
# frozen_string_literal: true
# -Wtabs out of the tree's cabal files (a flag this compiler lacks), into
# the strip's REMOVED_WARNINGS, and the corpus stripped as add.rb does
# (the manifest paths that are not in-tree, and the projects' vendored
# copies).
require 'yaml'
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
Dir.chdir(ROOT)
FLAG = /[ \t]*-(?:W(?:no-)?|f(?:no-)?warn-)tabs\b/
files = `git grep -lE -- '-(Wno-|W|fno-warn-|fwarn-)tabs\\b' -- 'libraries/*.cabal'`.split("\n")
files.each do |f|
  lines = File.read(f).lines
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
old = "                        wrong-do-bind pattern-namespace-specifier].freeze\n"
abort 'strip.rb: list' unless s.scan(old).size == 1
s = s.sub(old) { "                        wrong-do-bind pattern-namespace-specifier\n                        tabs].freeze\n" }
File.write(p, s)
puts 'strip.rb: flag listed'
require_relative '../external-packages/lib/strip'
m = YAML.load_file('external-packages/manifest.yaml')
pkgs = m.is_a?(Hash) ? m['packages'] : m
dirs = pkgs.reject { |e| e['source'] && e['source']['tree'] }.map { |e| File.join(ROOT, 'external-packages', e['path']) }.select { |d| Dir.exist?(d) }
dirs += Dir.glob(File.join(ROOT, 'external-packages', 'projects', '*', 'vendored', '*')).select { |d| File.directory?(d) }
changed = dirs.flat_map { |d| Strip.tree(d) }
puts "corpus: #{changed.size} file(s) stripped"
