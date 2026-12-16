#!/usr/bin/env ruby
# frozen_string_literal: true
# Tabs in Haskell code (2026-12-14, -Wtabs deleted, a tab in code an error):
# `scan` lists, for the given files or directories, each file with a tab
# the lexer sees as whitespace, with the count, and `fix` replaces every
# such tab with spaces up to the next tab stop (every 8 columns, as the
# lexer advances), so that layout is unchanged. Tabs inside comments,
# string and character literals and `#` lines stay: the lexer never sees
# them (a string gap and a multiline literal included), and the user keeps
# them. A pragma's interior is code. In a literate
# source (.lhs, .ly) only the bird-track lines and the lines inside a
# \begin{code} block are code.
#   detab.rb scan|fix PATH... [--dry]
mode = ARGV.shift
dry = ARGV.delete('--dry')
abort 'detab.rb scan|fix PATH... [--dry]' unless %w[scan fix].include?(mode) && !ARGV.empty?
EXTS = %w[.hs .hsc .hs-boot .x .y .ly .lhs].freeze
files = ARGV.flat_map do |p|
  File.directory?(p) ? Dir.glob(File.join(p, '**', '*')).select { |f| File.file?(f) && EXTS.include?(File.extname(f)) } : [p]
end.uniq.sort

# a byte mask of the source: comments, strings, chars and `#` lines are
# blanked (newlines kept); pragmas `{-# ... #-}` are code
def mask(src)
  out = src.dup
  n = src.bytesize
  blank = lambda { |from, to| from.upto(to - 1) { |x| out.setbyte(x, 32) unless src.getbyte(x) == 10 } }
  i = 0
  depth = 0
  while i < n
    c = src.getbyte(i)
    two = src.byteslice(i, 2)
    if depth > 0
      if two == '-}'
        depth -= 1
        blank.call(i, i + 2)
        i += 2
      elsif two == '{-'
        depth += 1
        blank.call(i, i + 2)
        i += 2
      else
        blank.call(i, i + 1)
        i += 1
      end
    elsif two == '{-' && src.byteslice(i, 3) != '{-#'
      depth = 1
      blank.call(i, i + 2)
      i += 2
    elsif two == '--' && src.match?(/\G--+(?![!#$%&*+.\/<=>?@\\^|~:])/n, i)
      j = src.index("\n", i) || n
      blank.call(i, j)
      i = j
    elsif src.byteslice(i, 3) == '"""'
      # a multiline string literal, to its closing triple quote
      j = src.index('"""', i + 3) || n - 3
      blank.call(i, [j + 3, n].min)
      i = j + 3
    elsif c == 34
      j = i + 1
      while j < n && src.getbyte(j) != 34
        if src.getbyte(j) == 92
          # an escape, or a string gap: backslash, whitespace, backslash
          if j + 1 < n && [9, 10, 13, 32].include?(src.getbyte(j + 1))
            j += 1
            j += 1 while j < n && [9, 10, 13, 32].include?(src.getbyte(j))
            j += 1 # the closing backslash of the gap
          else
            j += 2
          end
        else
          j += 1
        end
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

# a literate source with its prose lines blanked (newlines kept): a
# bird-track line is code, and so is every line between a \begin{code}
# and the next \end{code} (the two delimiter lines are not)
def blank(l) = l.end_with?("\n") ? ' ' * (l.bytesize - 1) + "\n" : ' ' * l.bytesize

def literate(src)
  incode = false
  src.each_line.map do |l|
    if incode
      if l.start_with?('\end{code}')
        incode = false
        blank(l)
      else
        l
      end
    elsif l.start_with?('\begin{code}')
      incode = true
      blank(l)
    elsif l.start_with?('>')
      l
    else
      blank(l)
    end
  end.join.b
end

total_files = 0
total_tabs = 0
hand = []
files.each do |f|
  src = File.binread(f)
  next unless src.include?("\t")
  code = mask(%w[.lhs .ly].include?(File.extname(f)) ? literate(src) : src)
  # tabs in code, by byte offset
  offsets = []
  i = 0
  while (i = code.index("\t", i))
    offsets << i
    i += 1
  end
  next if offsets.empty?
  total_files += 1
  total_tabs += offsets.size
  if mode == 'scan'
    puts "#{f}: #{offsets.size}"
    next
  end
  # expand line by line, counting columns in characters (a multibyte
  # character is one column, as the lexer counts), earlier tabs expanded
  out = +''
  pos = 0
  src.each_line do |line|
    start = pos
    pos += line.bytesize
    cols = offsets.select { |o| o >= start && o < pos }.map { |o| o - start }
    if cols.empty?
      out << line
      next
    end
    text = line.dup.force_encoding('UTF-8')
    col = 0
    b = 0
    res = +''
    text.each_char do |ch|
      if ch == "\t" && cols.include?(b)
        width = 8 - (col % 8)
        res << ' ' * width
        col += width
      else
        res << ch
        col += 1 unless ch == "\n"
      end
      b += ch.bytesize
    end
    out << res.b
  end
  File.binwrite(f, out) unless dry
  puts "#{f}: #{offsets.size} tab#{offsets.size == 1 ? '' : 's'} expanded"
end
warn "#{total_tabs} tabs in code in #{total_files} files#{mode == 'scan' ? '' : ' expanded'}"
hand.each { |h| warn "hand: #{h}" }
