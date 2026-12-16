#!/usr/bin/env ruby
# frozen_string_literal: true
# Typeable deriving sites (2026-12-14, -Wderiving-typeable deleted: a derived
# Typeable instance is an error). `scan` lists them, `fix` removes them: the
# Typeable item of a deriving clause (the whole clause when Typeable was its
# only class), a standalone `deriving instance ... Typeable T` declaration,
# and then the Typeable item of an import list when the file no longer
# mentions Typeable outside its import declarations, and an import of the
# whole of Data.Typeable or Data.Data when the file uses none of the names
# those modules export (their export lists are read from base's sources).
# Comments, strings and `#` lines are masked; a list left with only a CPP
# conditional loses it.
#   rewrite-dt.rb scan|fix PATH... [--dry] [--corpus]
# --corpus takes the manifest package paths and projects/*/vendored/* under
# external-packages instead of PATHs.
require 'yaml'
mode = ARGV.shift
dry = ARGV.delete('--dry')
corpus = ARGV.delete('--corpus')
abort 'rewrite-dt.rb scan|fix PATH... [--dry] [--corpus]' unless %w[scan fix].include?(mode) && (corpus || !ARGV.empty?)
EXTS = %w[.hs .hsc .hs-boot .lhs].freeze
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
Dir.chdir(ROOT)
paths = ARGV.dup
if corpus
  pkgs = YAML.load_file('external-packages/manifest.yaml')['packages'].select { |e| e['path'] }
  paths += pkgs.map { |e| File.join('external-packages', e['path']) }.uniq
  paths += Dir.glob('external-packages/projects/*/vendored/*')
end
files = paths.flat_map do |p|
  File.directory?(p) ? Dir.glob(File.join(p, '**', '*')).select { |f| File.file?(f) && EXTS.include?(File.extname(f)) && f !~ %r{/dist/|haskell-src-exts/tests/examples/} } : (File.file?(p) ? [p] : [])
end.uniq.sort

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
      if two == '-}' then depth -= 1; blank.call(i, i + 2); i += 2
      elsif two == '{-' then depth += 1; blank.call(i, i + 2); i += 2
      else blank.call(i, i + 1); i += 1 end
    elsif two == '{-'
      depth = 1; blank.call(i, i + 2); i += 2
    elsif two == '--' && src.match?(/\G--+(?![!#$%&*+.\/<=>?@\\^|~:])/n, i)
      j = src.index("\n", i) || n; blank.call(i, j); i = j
    elsif c == 34
      j = i + 1
      while j < n && src.getbyte(j) != 34
        j += src.getbyte(j) == 92 ? 2 : 1
      end
      blank.call(i, [j + 1, n].min); i = j + 1
    elsif c == 39 && (m = /\G'(\\[^']+|[^'\\])'/n.match(src, i))
      blank.call(i, i + m[0].bytesize); i += m[0].bytesize
    elsif c == 35 && (i.zero? || src.getbyte(i - 1) == 10)
      j = src.index("\n", i) || n; blank.call(i, j); i = j
    else
      i += 1
    end
  end
  out
end

TYPEABLE = /\A(?:[A-Z]\w*\.)*Typeable\z/
def line_of(src, pos) = src.byteslice(0, pos).count("\n") + 1
def line_start(src, pos) = (src.rindex("\n", pos - 1) || -1) + 1
def line_end(src, pos) = src.index("\n", pos) || src.bytesize

# the items of a parenthesised list starting at the `(` at pos: [[s, e], ...]
# spans of the raw text between commas (depth 0), and the position after `)`
def list_items(m, open)
  depth = 0; i = open; items = []; s = open + 1
  while i < m.bytesize
    ch = m.getbyte(i)
    if ch == 40 then depth += 1
    elsif ch == 41
      depth -= 1
      if depth.zero? then items << [s, i]; return [items, i + 1] end
    elsif ch == 44 && depth == 1 then items << [s, i]; s = i + 1
    end
    i += 1
  end
  nil
end

def trim_span(m, s, e)
  s += 1 while s < e && m.getbyte(s) <= 32
  e -= 1 while e > s && m.getbyte(e - 1) <= 32
  [s, e]
end

# a range of the source holding no line that starts with `#`
def cpp_free?(src, a, b) = !src.byteslice(a, b - a).match?(/^#/)

# the deletion ranges of item k of a comma list: with the comma after it,
# else with the comma before it, whichever crosses no CPP line; else the
# item's own text and the comma nearest to it on its own line
def item_deletion(src, m, items, k)
  s, e = items[k]; ts, te = trim_span(m, s, e)
  cands = []
  if k < items.size - 1
    ne = items[k + 1][0]
    ne += 1 while ne < m.bytesize && m.getbyte(ne) <= 32 && m.getbyte(ne) != 10
    cands << [ts, ne]
  end
  cands << [items[k - 1][1], te] if k.positive?
  cands = cands.reverse if k == items.size - 1
  found = cands.find { |a, b| cpp_free?(src, a, b) }
  return [found] if found
  ls = line_start(src, ts); le = line_end(src, te)
  line = m.byteslice(ls, le - ls)
  if line.strip =~ /\A,?\s*\S+\s*,?\z/ && line.count(',') <= 1
    [[ls, le < src.bytesize ? le + 1 : le]] + (k.positive? && line.strip.start_with?(',') ? [] : [[items[k - 1][1], items[k - 1][1] + 1]])
  else
    [[ts, te]]
  end
end

# plan the edits of one source: [[s, e, replacement], ...] and the site list
def plan(src)
  m = mask(src)
  edits = []; sites = []; hand = []
  # deriving clauses (not standalone)
  m.to_enum(:scan, /\bderiving\b(?!\s+(?:stock\s+|anyclass\s+|newtype\s+)?instance\b)(?:\s+(?:stock|anyclass|newtype))?\s*/).each do
    md = Regexp.last_match
    kw = md.begin(0); after = md.end(0)
    if m.getbyte(after) == 40
      r = list_items(m, after) or (hand << "#{line_of(src, kw)}: unbalanced deriving list"; next)
      items, close = r
      texts = items.map { |s, e| ts, te = trim_span(m, s, e); m.byteslice(ts, te - ts) }
      ty = items.each_index.select { |k| texts[k] =~ TYPEABLE }
      next if ty.empty?
      items.each_with_index { |(s, e), k| hand << "#{line_of(src, s)}: Typeable with annotation #{texts[k].inspect}" if texts[k] =~ /\bTypeable\b/ && texts[k] !~ TYPEABLE }
      if ty.size == items.size
        edits << clause_removal(src, m, kw, close)
        sites << [line_of(src, kw), 'clause-only']
      else
        ty.reverse_each do |k|
          ts, = trim_span(m, *items[k])
          item_deletion(src, m, items, k).each { |a, b| edits << [a, b, ''] }
          sites << [line_of(src, ts), 'clause-item']
        end
      end
    else
      md2 = /\G(?:[A-Z]\w*\.)*[A-Z]\w*/.match(m, after)
      next unless md2
      next unless md2[0] =~ TYPEABLE
      edits << clause_removal(src, m, kw, md2.end(0))
      sites << [line_of(src, kw), 'clause-only']
    end
  end
  # standalone deriving of Typeable
  m.to_enum(:scan, /\bderiving\s+(?:(?:stock|anyclass|newtype)\s+)?instance\b/).each do
    md = Regexp.last_match
    kw = md.begin(0); inst_end = md.end(0)
    # the declaration's extent: to the end of the line, continued while
    # parens are open or the line ends with => or , or the next line is
    # indented deeper than the keyword's line
    indent = kw - line_start(src, kw)
    e = line_end(src, inst_end)
    loop do
      seg = m.byteslice(kw, e - kw)
      open = seg.count('(') - seg.count(')')
      nxt = e + 1
      break if nxt >= src.bytesize
      nl_end = line_end(src, nxt)
      nline = m.byteslice(nxt, nl_end - nxt)
      deeper = nline =~ /\A\s*\S/ && nline[/\A\s*/].size > indent
      cont = open > 0 || seg =~ /(=>|,)\s*\z/ || (deeper && nline !~ /\A\s*(deriving|data|newtype|type|class|instance|import)\b/)
      break unless cont
      e = nl_end
    end
    body = m.byteslice(kw, e - kw)
    after_inst = inst_end - kw
    rest = body[after_inst..]
    # drop a context: text up to a depth-0 `=>`
    depth = 0; cut = nil
    rest.each_char.with_index do |ch, k|
      depth += 1 if ch == '('
      depth -= 1 if ch == ')'
      if depth.zero? && rest[k, 2] == '=>' then cut = k + 2; break end
    end
    head = cut ? rest[cut..] : rest
    cls = head[/\A\s*(?:\(\s*)?((?:[A-Z]\w*\.)*[A-Z]\w*)/, 1]
    next unless cls
    next unless cls =~ TYPEABLE
    ls = line_start(src, kw)
    le = e < src.bytesize ? e + 1 : e
    edits << [ls, le, '']
    sites << [line_of(src, kw), 'standalone']
  end
  [edits, sites, hand, m]
end

# removal of a whole clause from the keyword to `stop`: the whole line(s)
# when the clause stands alone on them, else the clause with the space before it
def clause_removal(src, m, kw, stop)
  ls = line_start(src, kw); le = line_end(src, stop - 1)
  before = m.byteslice(ls, kw - ls); after = m.byteslice(stop, le - stop)
  if before.strip.empty? && after.strip.empty?
    [ls, le < src.bytesize ? le + 1 : le, '']
  else
    s = kw
    s -= 1 while s > 0 && [32, 9].include?(src.getbyte(s - 1))
    [s, stop, '']
  end
end

def apply(src, edits)
  out = src.dup
  edits.sort_by { |s, _, _| -s }.each { |s, e, r| out[s...e] = r }
  out
end

# the names a module of base exports, from its source's export list
def exports_of(path)
  hdr = File.read(path)[/^module\s+[\w.]+\s*\((.*?)\)\s*where/m, 1] or abort "no export list in #{path}"
  hdr = hdr.gsub(/--[^\n]*/, '').gsub(/\{-.*?-\}/m, '')
  hdr.scan(/\(([^()\s]+)\)|([A-Za-z_][\w']*)/).flatten.compact.reject { |n| %w[module pattern type ..].include?(n) || n.size < 2 }.uniq
end
WHOLE = {
  'Data.Typeable' => exports_of('libraries/base/src/Data/Typeable.hs'),
  'Data.Data' => exports_of('libraries/base/src/Data/Data.hs') + exports_of('libraries/base/src/Data/Typeable.hs'),
  'Data.Dynamic' => exports_of('libraries/base/src/Data/Dynamic.hs') + exports_of('libraries/base/src/Data/Typeable.hs')
}.freeze

# the import edits of a source that no longer mentions Typeable in code
def import_edits(src)
  m = mask(src)
  # a `#` line is blanked by the mask and would then read as an indented
  # continuation of the import above it: keep such lines as they are
  pos = 0
  src.each_line { |l| m[pos, l.bytesize] = l if l.start_with?('#'); pos += l.bytesize }
  # the import declarations: from `import` at a line start to the line
  # before the next line that starts at column 0
  decls = []
  m.to_enum(:scan, /^(?:> )?import\b[^\n]*(?:\n(?=(?:> )?[ \t])[^\n]*)*/).each { |_| md = Regexp.last_match; decls << [md.begin(0), md.end(0)] }
  code = m.dup
  decls.each { |s, e| s.upto(e - 1) { |x| code.setbyte(x, 32) unless code.getbyte(x) == 10 } }
  # the `#` lines kept visible for the declarations are not code (an
  # `#include "Typeable.h"` in a dead branch kept SafeSemaphore's import)
  pos = 0
  src.each_line { |l| (l.start_with?('#') && l.bytesize > 1) && (pos.upto(pos + l.bytesize - 2) { |x| code.setbyte(x, 32) }); pos += l.bytesize }
edits = []; sites = []
# a whole-module import of Data.Typeable or Data.Data none of whose
# names the code uses
decls.each do |s, e|
  text = m.byteslice(s, e - s)
  md = text.match(/\A(?:> )?import\s+(qualified\s+)?(Data\.Typeable|Data\.Data|Data\.Dynamic)(\s+qualified)?(\s+as\s+([A-Z][\w.]*))?\s*\z/) or next
  names = WHOLE[md[2]]
  used = if (q = md[5] || ((md[1] || md[3]) ? md[2] : nil))
           code =~ /\b#{Regexp.escape(q)}\.\S/
         else
           names.any? { |n| n =~ /\A[A-Za-z_]/ ? code =~ /(?<![\w.'])#{Regexp.escape(n)}(?![\w'])/ : code.include?(n) }
         end
  next if used
  ls = line_start(src, s); le = line_end(src, e - 1)
  edits << [ls, le < src.bytesize ? le + 1 : le, '']
  sites << [line_of(src, s), 'import-module']
end
return [edits, sites] if code =~ /\bTypeable\b/
  decls.each do |s, e|
    text = m.byteslice(s, e - s)
    open = text.index('(') or next
    next if text[0, open] =~ /\bhiding\b/
    r = list_items(m, s + open) or next
    items, close = r
    texts = items.map { |a, b| ta, tb = trim_span(m, a, b); m.byteslice(ta, tb - ta) }
    ty = items.each_index.select { |k| texts[k] =~ /\ATypeable(\s*\(\s*\.\.\s*\))?\z/ }
    next if ty.empty?
    if ty.size == items.size
      ls = line_start(src, s); le = line_end(src, close - 1)
      edits << [ls, le < src.bytesize ? le + 1 : le, '']
      sites << [line_of(src, s), 'import-decl']
    else
      ty.reverse_each do |k|
        ta, = trim_span(m, *items[k])
        item_deletion(src, m, items, k).each { |a, b| edits << [a, b, ''] }
        sites << [line_of(src, ta), 'import-item']
      end
    end
  end
  [edits, sites]
end

# lines left blank inside an edited region, and a CPP conditional left empty
def tidy(out, src)
  # an `#if` line followed (blank lines between) by `#endif`: both go
  # an empty conditional the original also had (as many times) stays
  seen = Hash.new(0)
  out = out.gsub(/^#if[^\n]*\n(?:[ \t]*\n)*#endif[^\n]*\n/) { |blk| seen[blk] += 1; seen[blk] <= src.scan(blk).size ? blk : '' }
  # a line that is only whitespace but was not so in the original is a
  # trace of an item removal: delete it when the next line starts with ,
  # or ) or the previous line ends with ( or ,
  lines = out.lines
  keep = []
  lines.each_with_index do |l, i|
    if l.strip.empty? && !l.empty? && i.positive? && lines[i - 1] =~ /[(,]\s*\n\z/ && lines[i + 1].to_s =~ /\A\s*[,)]/
      next
    end
    keep << l
  end
  keep.join
end

total = Hash.new(0); files_hit = 0; hands = []
files.each do |f|
  src = File.binread(f)
  next unless src.include?('Typeable')
  edits, sites, hand, = plan(src)
  hand.each { |h| hands << "#{f}:#{h}" }
  next if edits.empty? && hand.empty?
  out = edits.empty? ? src : tidy(apply(src, edits), src)
  iedits, isites = edits.empty? ? [[], []] : import_edits(out)
  out = tidy(apply(out, iedits), src) unless iedits.empty?
  all = sites + isites
  files_hit += 1 unless all.empty?
  all.each { |_, kind| total[kind] += 1 }
  if mode == 'scan'
    all.sort.each { |ln, kind| puts "#{f}:#{ln}: #{kind}" }
  else
    File.binwrite(f, out) unless dry || out == src
    puts "#{f}: #{all.map { |_, k| k }.tally.map { |k, n| "#{k} #{n}" }.join(', ')}" unless all.empty?
  end
end
warn "#{total.values.sum} sites in #{files_hit} files: #{total.map { |k, n| "#{k} #{n}" }.join(', ')}#{dry ? ' (dry)' : ''}"
hands.each { |h| warn "hand: #{h}" }
