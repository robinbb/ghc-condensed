# frozen_string_literal: true
# GADTs, GADTSyntax and ExistentialQuantification are hard-coded on: drop
# their names from the tree's pragmas, cabal fields and GHCi scripts, or,
# with --corpus, from the corpus as add.rb strips them (the manifest paths
# and the vendored copies). Only these names are dropped, so a file's other
# pragmas and flags are left as they are. Writes the changed paths to
# ARGV's last argument.
#   strip-gadts.rb OUT
#   strip-gadts.rb --corpus OUT
require 'yaml'
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
Dir.chdir(ROOT)
require "#{ROOT}/external-packages/lib/strip"
NAMES = %w[GADTs GADTSyntax ExistentialQuantification].freeze
out = ARGV.last or abort 'usage: strip-gadts.rb [--corpus] OUT'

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
  flag = /[ \t]+-X(?:No)?(?:#{NAMES.join('|')})\b/
  Dir.glob('testsuite/**/*.script').sort.each do |f|
    old = File.read(f)
    new = Strip.text(old, NAMES, {})
    new = new.lines.filter_map do |l|
      next l unless l =~ /\A:seti?\s/ && l.match?(flag)

      r = l.gsub(flag, '')
      r.strip.match?(/\A:seti?\z/) ? nil : r
    end.join
    next if new == old

    File.write(f, new)
    changed << f
  end
end
changed = changed.map { |f| f.sub("#{ROOT}/", '') }.uniq.sort
File.write(out, changed.map { |f| "#{f}\n" }.join)
puts "#{changed.size} file(s) stripped"
