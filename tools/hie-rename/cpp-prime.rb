#!/usr/bin/env ruby
# frozen_string_literal: true
#
# Changed lines (vs HEAD) of CPP files where a lone prime precedes a token
# some header or the file itself #defines: traditional CPP reads the prime
# as an unterminated character literal and stops expanding the line there.
#
#   cpp-prime.rb PATH...
require 'set'
HEADERS = Hash.new { |h, k| h[k] = [] }
Dir.glob(["rts/include/**/*.h", "compiler/**/*.h", "libraries/**/*.h", "external-packages/**/*.h", "_build-lateccs/stage1/**/*.h", "utils/**/*.h"]).each { |p| HEADERS[File.basename(p)] << p }
DEFS = {}
def defs_of(name, seen = Set.new)
  return Set.new if seen.include?(name)
  seen << name
  out = Set.new
  HEADERS[File.basename(name)].each do |p|
    txt = (File.read(p, encoding: "BINARY") rescue "")
    out.merge(txt.scan(/^\s*#\s*define\s+(\w+)/n).flatten)
    txt.scan(/^\s*#\s*include\s+["<]([^">]+)[">]/n).flatten.each { |i| out.merge(defs_of(i, seen)) }
  end
  out
end
diff = `git diff -U0 --no-color -- #{ARGV.join(' ')}`.force_encoding('BINARY')
file = nil
ln = nil
own = {}
hits = 0
diff.each_line do |l|
  if l.start_with?('+++ ') then file = l[6..].chomp
  elsif l =~ /\A@@ -\d+(?:,\d+)? \+(\d+)/n then ln = $1.to_i
  elsif l.start_with?('+') && file
    t = l[1..].chomp
    src = (own[file] ||= (File.read(file, encoding: 'BINARY') rescue ''))
    if src =~ /LANGUAGE[^#\n]*\bCPP\b|^#\s*(if|define|include)/n || file.end_with?('.hsc', '.x', '.y')
      local = Set.new(src.scan(/^\s*#\s*define\s+(\w+)/n).flatten)
      src.scan(/^\s*#\s*include\s+["<]([^">]+)[">]/n).flatten.each { |i| local.merge(DEFS[i] ||= defs_of(i)) }
      code = t.sub(/--.*/n, '').gsub(/"(?:\\.|[^"\\])*"/n, '""')
      # the text after an odd count of primes is inside a char literal
      q = 0
      code.scan(/'|[A-Za-z_][\w']*/n) do |tok|
        if tok == "'" then q += 1
        else
          q += tok.count("'")
          name = tok.delete("'")
          if q.odd? && local.include?(name)
            puts "#{file}:#{ln}: #{name} | #{t.strip[0, 110]}"
            hits += 1
            break
          end
        end
      end
    end
    ln += 1
  end
end
warn "#{hits} lines"
