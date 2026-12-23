#!/usr/bin/env ruby
# frozen_string_literal: true
# -Wterm-variable-capture is in -Wall (2026-12-23): rename the type
# variables a signature quantifies implicitly under the name of a term in
# scope. Reads sites (path<TAB>line<TAB>col<TAB>name, the signature's start
# as GHC reports it; tools/tvc-sites.rb writes them from a build log) and, in
# the signature that starts there and runs over the lines indented further,
# renames every occurrence of the name outside comments and strings to the
# name with primes added until no identifier of the file has it. An
# implicitly quantified variable scopes over its signature alone, so
# nothing outside changes. Sites whose line does not start a signature
# (an instance head, a pattern signature, whose variables scope over its
# pattern's whole scope) are listed for a hand edit.
#   rename-tvc.rb SITES
require 'set'
sites = File.readlines(ARGV.fetch(0), chomp: true).map { |l| l.split("\t") }
by_file = sites.group_by(&:first)
hand = []
renamed = 0
IDENT = /[A-Za-z_][A-Za-z0-9_']*/

# Blank out comments and string literals, keeping columns.
def mask(text)
  out = text.dup
  i = 0
  depth = 0
  while i < out.size
    if depth.positive?
      if out[i, 2] == '-}'
        depth -= 1
        out[i, 2] = '  '
        i += 2
      elsif out[i, 2] == '{-'
        depth += 1
        out[i, 2] = '  '
        i += 2
      else
        out[i] = ' ' unless out[i] == "\n"
        i += 1
      end
    elsif out[i, 2] == '{-'
      depth += 1
      out[i, 2] = '  '
      i += 2
    elsif out[i, 2] == '--' && out[i..] =~ /\A--+(?![!#$%&*+.\/<=>?@\\^|~:])/
      j = out.index("\n", i) || out.size
      out[i...j] = ' ' * (j - i)
      i = j
    elsif out[i] == "'" && (i.zero? || out[i - 1] !~ /[A-Za-z0-9_']/) &&
          (lit = out[i..][/\A'(?:\\[^']+|[^'\\])'/])
      i += lit.size # a character literal, which may hold a quote
    elsif out[i] == '"'
      j = i + 1
      j += (out[j] == '\\' ? 2 : 1) while j < out.size && out[j] != '"' && out[j] != "\n"
      out[i..j] = ' ' * (j - i + 1) if j < out.size
      i = j + 1
    else
      i += 1
    end
  end
  out
end

by_file.each do |path, list|
  text = File.read(path)
  lines = text.lines
  masked = mask(text).lines
  idents = text.scan(IDENT).to_set
  # one fresh name per name and file: each signature's variable is its own
  fresh_for = Hash.new do |h, name|
    f = "#{name}'"
    f += "'" while idents.include?(f)
    h[name] = f
  end
  list.each do |_, line_s, col_s, name|
    line = line_s.to_i
    col = col_s.to_i
    first = masked[line - 1].to_s
    # A signature starts a line or follows `where` or `let`; anything else
    # is a pattern signature, whose variables scope beyond it.
    prefix = first[0, col - 1].to_s
    unless prefix =~ /\A\s*(?:.*\b(?:where|let)\s+)?\z/ &&
           first[(col - 1)..] =~ /\A[a-z_][A-Za-z0-9_']*\s*(,|::|\z)/
      hand << [path, line, col, name, lines[line - 1].to_s.strip]
      next
    end
    # The signature: its first line and the lines indented further.
    last = line
    (line...lines.size).each do |k|
      l = masked[k]
      break unless l.strip.empty? || l[/\A */].size >= col

      last = k + 1
    end
    last -= 1 while last > line && masked[last - 1].strip.empty?
    fresh = fresh_for[name]
    pat = /(?<![A-Za-z0-9_'.])#{Regexp.escape(name)}(?![A-Za-z0-9_'])/
    n = 0
    # The names before the `::` are the ones declared, never the variable.
    seen_colons = false
    (line..last).each do |k|
      src = lines[k - 1].dup
      m = masked[k - 1]
      start = k == line ? col - 1 : 0
      unless seen_colons
        c = m.index('::', start)
        if c.nil?
          next
        end

        seen_colons = true
        start = c + 2
      end
      offsets = []
      m.to_enum(:scan, pat).each { offsets << Regexp.last_match.begin(0) }
      offsets.select { |o| o >= start }.reverse_each do |o|
        src[o, name.size] = fresh
        n += 1
      end
      lines[k - 1] = src
      # keep the mask's columns in step with the source
      masked[k - 1] = mask(src)
    end
    renamed += n
    warn "#{path}:#{line}: no occurrence of #{name}" if n.zero?
  end
  File.write(path, lines.join)
end
puts "#{renamed} occurrence(s) renamed"
hand.each { |h| puts "hand: #{h[0]}:#{h[1]}:#{h[2]} #{h[3]} | #{h[4]}" }
