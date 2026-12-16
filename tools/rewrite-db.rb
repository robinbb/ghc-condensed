#!/usr/bin/env ruby
# frozen_string_literal: true
# Bind the discarded result of a `do` body statement to a wildcard, the
# fix the compiler suggests: `e` becomes `_ <- e` at every site of a list
# `path<TAB>line<TAB>col` (the location GHC-81995 or GHC-08838 reports,
# the statement's first token; repo-relative or absolute paths). The
# compiler reports the statement's first line only, so the statement's
# continuation lines, every following line indented past the statement's
# column up to the first that is not (blank, comment-only and CPP lines
# are skipped, and not shifted), move right by the five characters the
# insertion adds, which keeps a layout block the statement opens on its
# first line aligned (`forM xs $ \x -> do foo` with `bar` under `foo`).
# A compiler column counts a tab as a jump to the next multiple of 8; a
# shifted line's leading tabs become spaces. Sites of a line are done
# right to left, lines bottom up. Each site's line is printed before and
# after for review; a site whose column holds a space is refused.
#   rewrite-db.rb SITES [--dry]
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
dry = ARGV.delete('--dry')
sites_file = ARGV[0] or abort 'rewrite-db.rb SITES [--dry]'
sites = File.readlines(sites_file).map(&:chomp).reject(&:empty?).map do |l|
  path, ln, col = l.split("\t")
  path = File.join(ROOT, path) unless path.start_with?('/')
  [path, ln.to_i, col.to_i]
end.uniq

# the character index of a compiler column, tabs expanded to 8
def index_of(line, col)
  v = 1
  line.each_char.with_index do |c, i|
    return i if v >= col
    v = c == "\t" ? ((v - 1) / 8 + 1) * 8 + 1 : v + 1
  end
  line.size
end

def indent_width(line)
  v = 0
  line.each_char do |c|
    case c
    when ' ' then v += 1
    when "\t" then v = (v / 8 + 1) * 8
    else break
    end
  end
  v
end

refused = 0
sites.group_by(&:first).sort.each do |path, ss|
  text = File.binread(path).force_encoding('UTF-8')
  lines = text.split(/(?<=\n)/)
  ss.sort_by { |(_, ln, col)| [-ln, -col] }.each do |(_, ln, col)|
    line = lines[ln - 1] or (warn "#{path}:#{ln}: no such line"; refused += 1; next)
    i = index_of(line, col)
    if line[i].nil? || line[i] =~ /\s/
      warn "#{path}:#{ln}:#{col}: refused, column holds #{line[i].inspect}: #{line.chomp}"
      refused += 1
      next
    end
    if line[i, 5] == '_ <- '
      warn "#{path}:#{ln}:#{col}: already bound: #{line.chomp}"
      next
    end
    before = line.chomp
    lines[ln - 1] = line[0, i] + '_ <- ' + line[i..]
    # continuation lines; a literate file's bird track counts as a space,
    # as unlit makes it
    bird = path.end_with?('.lhs')
    j = ln
    shifted = 0
    while j < lines.size
      l = lines[j]
      l = ' ' + l[1..] if bird && l.start_with?('>')
      stripped = l.lstrip
      if stripped.empty? || stripped.start_with?('--') || stripped.start_with?('#')
        j += 1
        next
      end
      w = indent_width(l)
      break unless w > col - 1 # the statement's own column, 0-based width
      lines[j] = (bird && lines[j].start_with?('>') ? '>' + ' ' * (w + 4) : ' ' * (w + 5)) + stripped
      shifted += 1
      j += 1
    end
    puts "#{path.sub("#{ROOT}/", '')}:#{ln}:#{col}"
    puts "  - #{before}"
    puts "  + #{lines[ln - 1].chomp}"
    puts "    (#{shifted} continuation line#{shifted == 1 ? '' : 's'} shifted)" if shifted.positive?
  end
  File.binwrite(path, lines.join) unless dry
end
warn "#{refused} site(s) refused" if refused.positive?
