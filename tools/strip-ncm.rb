# frozen_string_literal: true
# The corpus stripped as add.rb does, after noncanonical-monoid-instances
# joined the strip's REMOVED_WARNINGS (2026-12-18):
# -Wno-noncanonical-monoid-instances and the other spellings leave pragmas
# and ghc-options. Lists the files it changed in ARGV[0].
require 'yaml'
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
Dir.chdir(ROOT)
require File.join(ROOT, 'external-packages/lib/strip')
m = YAML.load_file('external-packages/manifest.yaml')
pkgs = m.is_a?(Hash) ? m['packages'] : m
dirs = pkgs.reject { |e| e['source'] && e['source']['tree'] }.map { |e| File.join(ROOT, 'external-packages', e['path']) }.select { |d| Dir.exist?(d) }
dirs += Dir.glob(File.join(ROOT, 'external-packages', 'projects', '*', 'vendored', '*')).select { |d| File.directory?(d) }
changed = dirs.flat_map { |d| Strip.tree(d) }.uniq
File.write(ARGV[0], changed.map { |f| f.sub(ROOT + '/', '') + "\n" }.join)
puts "corpus: #{changed.size} file(s) stripped"
