# frozen_string_literal: true
# TypeFamilies is hard-coded on: drop its name from the tree's pragmas,
# cabal fields, GHCi scripts and the shell script that writes a test
# source, or, with --corpus, from the corpus as add.rb strips it (the
# manifest paths and the vendored copies). Only the one name is dropped,
# so a file's other pragmas and flags are left as they are. Writes the
# changed paths to ARGV's last argument.
#   strip-tf.rb OUT
#   strip-tf.rb --corpus OUT
require 'yaml'
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
Dir.chdir(ROOT)
require "#{ROOT}/external-packages/lib/strip"
NAMES = %w[TypeFamilies].freeze
out = ARGV.last or abort 'usage: strip-tf.rb [--corpus] OUT'

changed = []
if ARGV.include?('--corpus')
  m = YAML.load_file('external-packages/manifest.yaml')
  pkgs = m.is_a?(Hash) ? m['packages'] : m
  dirs = pkgs.reject { |e| e['source'] && e['source']['tree'] }
             .map { |e| File.join(ROOT, 'external-packages', e['path']) }.select { |d| Dir.exist?(d) }
  dirs += Dir.glob(File.join(ROOT, 'external-packages', 'projects', '*', 'vendored', '*')).select { |d| File.directory?(d) }
  changed = dirs.flat_map { |d| Strip.tree(d, NAMES, {}) }.uniq
else
  # Win32 is Windows-only and not kept in step.
  dirs = %w[compiler ghc utils nofib testsuite] +
         Dir.glob('libraries/*').select { |d| File.directory?(d) && !d.end_with?('/Win32') }
  changed = dirs.flat_map { |d| Strip.tree(File.join(ROOT, d), NAMES, {}) }
  # cabal.in files: the glob takes .cabal only.
  Dir.glob('{compiler,libraries/*}/*.cabal.in').each { |f| changed << f if Strip.file(f, NAMES, {}) }
  # GHCi scripts: a pragma typed at the prompt, and :set or :seti.
  Dir.glob('testsuite/**/*.script').sort.each do |f|
    old = File.read(f)
    new = Strip.text(old, NAMES, {})
    new = new.lines.filter_map do |l|
      next l unless l =~ /\A:seti?\s/ && l.include?('-XTypeFamilies')

      r = l.sub(/[ \t]+-XTypeFamilies\b/, '')
      r.strip.match?(/\A:seti?\z/) ? nil : r
    end.join
    next if new == old

    File.write(f, new)
    changed << f
  end
  f = 'testsuite/tests/perf/compiler/genMatchingTest'
  old = File.read(f)
  new = old.lines.reject { |l| l.include?('{-# LANGUAGE TypeFamilies #-}') }.join
  if new != old
    File.write(f, new)
    changed << f
  end
end
changed = changed.map { |f| f.sub("#{ROOT}/", '') }.uniq.sort
File.write(out, changed.map { |f| "#{f}\n" }.join)
puts "#{changed.size} file(s) stripped"
