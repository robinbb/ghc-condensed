#!/usr/bin/env ruby
# frozen_string_literal: true
# The `pattern` namespace specifier of import and export lists
# (2026-12-14, deleted with -Wpattern-namespace-specifier): `scan` lists
# the sites of the given files or directories by text (`path:line:col` of
# the keyword: a `pattern` token inside the module's export list or an
# import declaration's item list, at the list's own depth, followed by a
# constructor name or a parenthesised operator; comments, strings and `#`
# lines are masked, a subordinate list's token is reported for a hand
# edit); `data` rewrites the keyword to `data`; `cpp` keeps both forms for
# a module the bootstrap compiler (9.12, which lacks `data` there)
# compiles too, each run of adjacent site lines wrapped in
#   #if __GLASGOW_HASKELL__ >= 914 / data form / #else / pattern form /
#   #endif
# with `{-# LANGUAGE CPP #-}` added to a `.hs` file that has no CPP yet (a
# `.hsc` file's directives go through hsc2hs).
#   rewrite-pns.rb scan|data|cpp PATH... [--dry]
mode = ARGV.shift
dry = ARGV.delete('--dry')
abort 'rewrite-pns.rb scan|data|cpp PATH... [--dry]' unless %w[scan data cpp].include?(mode) && !ARGV.empty?
EXTS = %w[.hs .hsc .lhs-boot .hs-boot].freeze
files = ARGV.flat_map do |p|
  if File.directory?(p)
    Dir.glob(File.join(p, '**', '*')).select { |f| File.file?(f) && EXTS.include?(File.extname(f)) }
  else
    [p]
  end
end.uniq.sort

# code with comments, strings, chars and `#` lines blanked, byte for byte
# (a binary copy, so that indexing is constant-time on a large table)
def mask(text)
  src = text.b
  out = src.dup
  n = src.bytesize
  blank = lambda { |from, to| from.upto(to - 1) { |x| out.setbyte(x, 32) unless src.getbyte(x) == 10 } }
  i = 0
  depth = 0
  while i < n
    c = src.getbyte(i)
    two = src.byteslice(i, 2)
    if depth > 0
      if two == "-}"
        depth -= 1
        blank.call(i, i + 2)
        i += 2
      elsif two == "{-"
        depth += 1
        blank.call(i, i + 2)
        i += 2
      else
        blank.call(i, i + 1)
        i += 1
      end
    elsif two == "{-"
      depth = 1
      blank.call(i, i + 2)
      i += 2
    elsif two == "--" && src.match?(/\G--+(?![!#$%&*+.\/<=>?@\\^|~:])/n, i)
      j = src.index("\n", i) || n
      blank.call(i, j)
      i = j
    elsif c == 34
      j = i + 1
      while j < n && src.getbyte(j) != 34
        j += (src.getbyte(j) == 92 ? 2 : 1)
      end
      blank.call(i, [j + 1, n].min)
      i = j + 1
    elsif c == 39 && (m = /\G'(\\[^']+|[^'\\])'/n.match(src, i))
      blank.call(i, i + m[0].bytesize)
      i += m[0].bytesize
    elsif c == 35 && (i.zero? || src.getbyte(i - 1) == 10)
      j = src.index("\n", i) || n
      blank.call(i, j)
      i = j
    else
      i += 1
    end
  end
  out
end

# the index of the `)` matching the `(` at i, or nil
def matching(code, i)
  d = 0
  (i...code.bytesize).each do |k|
    case code.getbyte(k)
    when 40 then d += 1
    when 41
      d -= 1
      return k if d.zero?
    end
  end
  nil
end

# [start, stop] byte-index pairs of the export list and every import item list
def regions(code)
  rs = []
  if (m = code.match(/^[ \t]*module\s+[A-Z][\w.']*/n))
    i = m.end(0)
    while i < code.bytesize
      break if code.match?(/\G\s*where\b/n, i)
      if code.getbyte(i) == 40
        j = matching(code, i)
        rs << [i, j] if j
        break
      end
      break unless [9, 10, 13, 32].include?(code.getbyte(i))
      i += 1
    end
  end
  code.scan(/^[ \t]*import\b/n) do
    s = Regexp.last_match.begin(0)
    # the declaration runs over the following blank lines and lines
    # indented past the import keyword itself
    indent = code.match(/\G[ \t]*/n, s)[0].bytesize
    e = s
    while e < code.bytesize
      nl = code.index("\n", e)
      stop = nl ? nl + 1 : code.bytesize
      l = code.byteslice(e, stop - e)
      break if e > s && l.match?(/\S/n) && l[/\A[ \t]*/n].bytesize <= indent
      e = stop
    end
    k = code.index("(", s)
    next unless k && k < e
    j = matching(code, k)
    rs << [k, j] if j && j < e
  end
  rs
end

def sites_of(text)
  code = mask(text)
  found = []
  sub = []
  regions(code).each do |s, e|
    d = 0
    i = s
    while i <= e
      case code.getbyte(i)
      when 40 then d += 1
      when 41 then d -= 1
      when 112
        if (i.zero? || !code.byteslice(i - 1, 1).match?(/[\w']/n)) && code.byteslice(i, 7) == "pattern" && code.match?(/\G\s+[A-Z(]/n, i + 7)
          (d == 1 ? found : sub) << i
          i += 6
        end
      end
      i += 1
    end
  end
  [found.uniq, sub.uniq]
end

# line and character column of the byte offset i
def linecol(text, i)
  b = text.b
  line = b.byteslice(0, i).count("\n") + 1
  start = i.zero? ? 0 : (b.rindex("\n", i - 1) || -1) + 1
  [line, b.byteslice(start, i - start).force_encoding("UTF-8").size + 1]
end

total = 0
hand = []
files.each do |f|
  text = File.binread(f).force_encoding('UTF-8')
  next unless text.valid_encoding?
  found, sub = sites_of(text)
  sub.each { |i| l, c = linecol(text, i); hand << "#{f}:#{l}:#{c}: inside a subordinate list" }
  next if found.empty?
  total += found.size
  if mode == 'scan'
    found.each { |i| l, c = linecol(text, i); puts "#{f}:#{l}:#{c}" }
    next
  end
  lines = text.split(/(?<=\n)/)
  by_line = Hash.new { |h, k| h[k] = [] }
  found.each { |i| l, c = linecol(text, i); by_line[l - 1] << c - 1 }
  data_line = lambda do |k|
    l = lines[k].dup
    by_line[k].sort.reverse_each { |c| l[c, 7] = 'data' }
    l
  end
  if mode == 'data'
    by_line.each_key { |k| lines[k] = data_line.call(k) }
  else
    runs = []
    by_line.keys.sort.each do |k|
      if runs.any? && runs.last[1] == k - 1 then runs.last[1] = k else runs << [k, k] end
    end
    runs.reverse_each do |a, b|
      orig = lines[a..b]
      new = (a..b).map { |k| data_line.call(k) }
      lines[a..b] = ["#if __GLASGOW_HASKELL__ >= 914\n"] + new + ["#else\n"] + orig + ["#endif\n"]
    end
    if File.extname(f) == '.hs' && !text.match?(/\{-#\s*LANGUAGE[^#]*\bCPP\b/) && !text.match?(/^#(if|include|define)/)
      lines.unshift("{-# LANGUAGE CPP #-}\n")
    end
  end
  puts "#{f}: #{found.size} site(s)#{mode == 'cpp' ? ', cpp' : ''}"
  File.binwrite(f, lines.join) unless dry
end
warn "#{total} sites in #{files.size} files scanned" unless mode == 'scan'
hand.each { |h| warn "hand: #{h}" }
