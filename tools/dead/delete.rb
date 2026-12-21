#!/usr/bin/env ruby
# frozen_string_literal: true
# Deletes the definitions a dead-code pass found (tools/dead/leftovers.rb's
# TSV: class, kind, name, file:line, span lines, ...), for one class.
#
# Per definition: its span (a signature, or the equations with their
# where-blocks), a `-- |` or `{-|` doc comment directly above it, the
# pragmas naming it, its name in a multi-name signature, and its entries in
# export lists and in import item and hiding lists anywhere in the tree.
# The diff is read by hand afterwards; the build finds what this misses.
#
# Usage: ruby tools/dead/delete.rb TSV CLASS
require 'set'

ROOT = File.expand_path('../..', __dir__)
Dir.chdir(ROOT)
tsv, cls = ARGV
rows = File.readlines(tsv).map { |l| l.chomp.split("\t") }.select { |r| r[0] == cls }
names = rows.map { |r| r[2] }.to_set

by_file = Hash.new { |h, k| h[k] = [] }
rows.each do |_c, kind, name, loc, span|
  f, ln = loc.split(':')
  by_file[f] << [ln.to_i, span.to_i, name, kind]
end

PRAGMA = /\A\{-#\s*(INLINE|INLINABLE|INLINEABLE|NOINLINE|OPAQUE|SPECIALI[SZ]E|SCC)\b\s*(?:\[[^\]]*\]\s*)?([\w']+)/

by_file.each do |f, defs|
  break if ENV['ONLY_LISTS']
  lines = File.readlines(f)
  kill = Set.new
  defs.each do |ln, span, name, _kind|
    first = ln - 1
    last = first + span - 1
    sig = lines[first]
    if sig =~ /\A[a-z_][\w']*\s*,/ && sig =~ /::/
      # a multi-name signature: drop the name only
      head, rest = sig.split('::', 2)
      left = head.split(',').map(&:strip).reject { |x| x == name }
      lines[first] = "#{left.join(', ')} ::#{rest}"
      next
    end
    (first..last).each { |i| kill << i }
    # a doc comment directly above
    j = first - 1
    block = []
    j -= 1 while j >= 0 && lines[j] =~ /\A\s*--/ && (block.unshift(j) || true)
    if block.any? && lines[block.first] =~ /\A\s*--\s*[|^]/
      block.each { |i| kill << i }
    end
    if first.positive? && lines[first - 1] =~ /-\}\s*\z/
      k = first - 1
      k -= 1 while k.positive? && lines[k] !~ /\{-/
      kill.merge(k..(first - 1)) if lines[k] =~ /\{-\|/
    end
  end
  lines.each_with_index do |l, i|
    kill << i if (m = l.match(PRAGMA)) && names.include?(m[2]) && defs.any? { |d| d[2] == m[2] }
  end
  out = lines.each_with_index.reject { |_, i| kill.include?(i) }.map(&:first).join
  out.gsub!(/\n{4,}/, "\n\n\n")
  File.write(f, out)
end

# export lists, import items and hiding lists anywhere in the tree
files = `git ls-files -- compiler ghc utils libraries testsuite`.lines.map(&:chomp)
          .select { |f| f =~ /\.(hs|hs-boot|y|x|hsc|lhs)\z/ && File.file?(f) }
pat = names.map { |n| Regexp.escape(n) }.join('|')
files.each do |f|
  s = File.binread(f).force_encoding('UTF-8')
  next unless s.valid_encoding?
  next unless s =~ /\b(?:#{pat})\b/
  orig = s.dup
  regions = []
  if (m = s.match(/^module\b.*?\bwhere\b/m))
    regions << [m.begin(0), m.end(0)]
  end
  s.to_enum(:scan, /^import\b[^\n]*(?:\n[ \t]+[^\n]*)*/).each do
    regions << [Regexp.last_match.begin(0), Regexp.last_match.end(0)]
  end
  regions.sort.reverse.each do |a, b|
    text = s[a...b]
    t2 = text.dup
    names.each do |n|
      e = Regexp.escape(n)
      item = /(?:\b(?:data|pattern)\s+)?(?<![\w'.])#{e}(?![\w'])/
      t2.gsub!(/#{item.source}\s*,[ \t]*/, '')        # name followed by a comma
      t2.gsub!(/,\s*#{item.source}(?=\s*[)\n,{-])/, '') # comma then the name
      t2.gsub!(/\(\s*#{item.source}\s*\)/, '()')       # the only item
    end
    s[a...b] = t2 if t2 != text
  end
  File.write(f, s) if s != orig
end
