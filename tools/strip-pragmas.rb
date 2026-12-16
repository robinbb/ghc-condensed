# frozen_string_literal: true
# -Wunrecognised-pragmas and -Wmisplaced-pragmas into the strip's
# REMOVED_WARNINGS, and the corpus stripped as add.rb does.
require 'yaml'
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
Dir.chdir(ROOT)
p = 'external-packages/lib/strip.rb'
s = File.read(p)
old = "                        tabs].freeze\n"
abort 'strip.rb: list' unless s.scan(old).size == 1
s = s.sub(old) { "                        tabs unrecognised-pragmas misplaced-pragmas].freeze\n" }
File.write(p, s)
puts 'strip.rb: flags listed'
require '/home/anon/repos/robinbb/ghc-condensed/external-packages/lib/strip'
m = YAML.load_file('external-packages/manifest.yaml')
pkgs = m.is_a?(Hash) ? m['packages'] : m
dirs = pkgs.reject { |e| e['source'] && e['source']['tree'] }.map { |e| File.join(ROOT, 'external-packages', e['path']) }.select { |d| Dir.exist?(d) }
dirs += Dir.glob(File.join(ROOT, 'external-packages', 'projects', '*', 'vendored', '*')).select { |d| File.directory?(d) }
changed = dirs.flat_map { |d| Strip.tree(d) }.uniq
File.write(ARGV[0], changed.map { |f| f.sub(ROOT + '/', '') + "\n" }.join)
puts "corpus: #{changed.size} file(s) stripped"
