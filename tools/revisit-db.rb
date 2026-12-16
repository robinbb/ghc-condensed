#!/usr/bin/env ruby
# frozen_string_literal: true
# Revisit every `_ <- e` the do-bind rewrite (rewrite-db.rb) introduced
# and choose the better form where one is available:
#   * `mapM f xs` and its kin (forM, traverse, for, sequence, sequenceA,
#     replicateM, zipWithM, foldM, parsec's many/many1) become the
#     underscore form (`mapM_ f xs`, `skipMany p`), also under a lone
#     `liftIO $`/`lift $`/`runIO $`/`atomically $` or `liftIO (..)`, when
#     that name is in scope or an import already present can list it (the
#     item joins the import that lists the plain name, which goes when the
#     file no longer uses it); `for` falls back to `forM_` and `traverse`
#     to `mapM_` when the Foldable name is not available;
#   * any other statement follows the file's own style at HEAD, else its
#     package's: a file or package that uses `void` gets `void e` (`void
#     (e)` for a one-line application, `void $ e` for a `$` chain, a
#     keyword-headed or a multi-line statement), with `void` added to an
#     import of Control.Monad or Data.Functor already present when it is
#     not in scope; a file or package that uses `_ <- e` keeps it; with no
#     evidence either way, `void e` when `void` is in scope without an
#     import edit, else `_ <- e`.
# The sites come from the diff against HEAD: an added line equal to its
# removed line with `_ <- ` inserted (several per line allowed).
# Continuation lines (the lines the first rewrite shifted: every following
# line indented past the statement's column, blank, comment and CPP lines
# skipped) move by the change in the first line's length. The `>>=`/`>>`
# import consequences of the change back to a body statement are left to
# a typecheck round and fix-db-imports.rb.
#
#   revisit-db.rb inventory OUT.tsv       classify every site, print the table
#   revisit-db.rb apply OUT.tsv [--dry]   rewrite from the inventory; writes
#                                         OUT.forms.tsv (path, line, col, form)
require 'set'
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
Dir.chdir(ROOT)

# --- site inventory from the diff -------------------------------------
# the columns of the `_ <- ` insertions that turn `removed` into `added`
def insertion_cols(removed, added)
  rs = removed.lstrip
  as = added.lstrip
  k = (as.size - rs.size) / 5
  return [] unless k.positive? && as.size == rs.size + 5 * k
  occ = []
  i = -1
  occ << i while (i = as.index('_ <- ', i + 1))
  return [] if occ.size < k
  lead = added.size - as.size
  occ.combination(k).each do |cols|
    t = as.dup
    cols.sort.reverse.each { |c| t = t[0, c] + t[(c + 5)..] }
    return cols.map { |c| lead + c } if t == rs
  end
  []
end

def sites_from_diff
  sites = []
  path = nil
  hunk_new = nil
  removed = []
  added = []
  flush = lambda do
    if removed.size == added.size && !removed.empty?
      removed.each_with_index do |r, k|
        insertion_cols(r, added[k]).each { |col| sites << [path, hunk_new + k, col] }
      end
    end
    removed = []
    added = []
  end
  diff = `git diff -U0 HEAD -- . ':!external-packages/manifest.yaml' ':!*.cabal' ':!*.rst' ':!*.md' ':!*.stderr' ':!*.stdout' ':!*.T'`
  diff.each_line do |l|
    case l
    when /\A\+\+\+ b\/(.*)/
      flush.call
      path = Regexp.last_match(1)
    when /\A@@ -(\d+)(?:,\d+)? \+(\d+)(?:,\d+)? @@/
      flush.call
      hunk_new = Regexp.last_match(2).to_i
    when /\A---/ then nil
    when /\A-(.*)/m then removed << Regexp.last_match(1).chomp
    when /\A\+(.*)/m then added << Regexp.last_match(1).chomp
    end
  end
  flush.call
  sites
end

# --- a small lexer over the statement text -----------------------------
IDENT = /\A(?:[A-Z][\w']*\.)*[a-z_][\w']*/
QCON = /\A(?:[A-Z][\w']*\.)*[A-Z][\w']*/
OPSYM = /\A(?:[A-Z][\w']*\.)?[!#$%&*+.\/<=>?@\\^|\-~:]+/
KEYWORDS = %w[do case if let \\ of then else where mdo rec proc].freeze
Tok = Struct.new(:kind, :text, :pos) do
  def stop = pos + text.size
end

# depth-0 tokens of the statement up to (not including) the first lambda
# or keyword, which extends to the end; `stop` is the statement's end
# within the text (a depth-0 `;`, `,` or closing bracket) or nil
def lex_top(text)
  toks = []
  i = 0
  depth = 0
  n = text.size
  group_start = nil
  stop = nil
  while i < n
    c = text[i]
    rest = text[i..]
    if c =~ /\s/
      i += 1
      next
    end
    if rest.start_with?('--') && rest !~ /\A--+[!#$%&*+.\/<=>?@\\^|~:]/
      i = text.index("\n", i) || n
      next
    end
    if rest.start_with?('{-')
      d = 1
      j = i + 2
      while j < n && d.positive?
        if text[j, 2] == '{-' then d += 1; j += 2
        elsif text[j, 2] == '-}' then d -= 1; j += 2
        else j += 1
        end
      end
      i = j
      next
    end
    if c == '"'
      j = i + 1
      while j < n && text[j] != '"'
        j += 1 if text[j] == '\\'
        j += 1
      end
      toks << Tok.new(:lit, text[i..j], i) if depth.zero?
      i = j + 1
      next
    end
    if c == "'" && (m = rest.match(/\A'(?:\\[^']*|[^\\'])'/))
      toks << Tok.new(:lit, m[0], i) if depth.zero?
      i += m[0].size
      next
    end
    if '([{'.include?(c)
      group_start = i if depth.zero?
      depth += 1
      i += 1
      next
    end
    if ')]}'.include?(c)
      if depth.zero?
        stop = i
        break
      end
      depth -= 1
      toks << Tok.new(:group, text[group_start..i], group_start) if depth.zero?
      i += 1
      next
    end
    if depth.positive?
      i += 1
      next
    end
    if c == ';' || c == ','
      stop = i
      break
    end
    if c == '`'
      j = text.index('`', i + 1) || n
      toks << Tok.new(:op, text[i..j], i)
      i = j + 1
      next
    end
    if (m = rest.match(/\A\d[\w.]*/))
      toks << Tok.new(:lit, m[0], i)
      i += m[0].size
      next
    end
    if (m = rest.match(IDENT))
      if KEYWORDS.include?(m[0])
        toks << Tok.new(:kw, m[0], i)
        break
      end
      toks << Tok.new(:id, m[0], i)
      i += m[0].size
      next
    end
    if (m = rest.match(QCON))
      toks << Tok.new(:con, m[0], i)
      i += m[0].size
      next
    end
    if c == '\\'
      toks << Tok.new(:kw, '\\', i)
      break
    end
    if (m = rest.match(OPSYM))
      toks << Tok.new(:op, m[0], i)
      i += m[0].size
      next
    end
    toks << Tok.new(:lit, c, i)
    i += 1
  end
  [toks, stop]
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

# the statement text: the rest of the site line from after `_ <- `, then
# the continuation lines (indented past the site's column) up to the first
# that is not; also the indices (0-based) of the continuation lines
def statement_text(lines, ln, col, offset = 5)
  first = lines[ln - 1]
  text = +first[(col + offset)..].to_s
  cont = []
  j = ln
  while j < lines.size
    l = lines[j]
    stripped = l.lstrip
    if stripped.empty? || stripped.start_with?('--') || stripped.start_with?('#')
      j += 1
      next
    end
    break unless indent_width(l) > col
    cont << j
    text << l
    j += 1
  end
  [text, cont]
end

MAPPERS = {
  'mapM' => 'mapM_', 'forM' => 'forM_', 'traverse' => 'traverse_', 'for' => 'for_',
  'sequence' => 'sequence_', 'sequenceA' => 'sequenceA_', 'replicateM' => 'replicateM_',
  'zipWithM' => 'zipWithM_', 'foldM' => 'foldM_', 'many' => 'skipMany', 'many1' => 'skipMany1'
}.freeze
FALLBACK = { 'for_' => 'forM_', 'traverse_' => 'mapM_', 'sequenceA_' => 'sequence_' }.freeze
LIFTS = %w[liftIO lift runIO atomically liftBase].freeze

Shape = Struct.new(:kind, :head, :mapper, :toks, :stop, :has_kw)

# kind: :mapper (a mapper applied, possibly under a lift), :simple (an
# application without a depth-0 operator), :chain (the first depth-0
# operator is `$`), :infix (another operator first), :keyword, :empty
def classify(text)
  toks, stop = lex_top(text)
  return Shape.new(:empty, nil, nil, toks, stop, false) if toks.empty?
  has_kw = toks.last.kind == :kw
  head = toks.first
  return Shape.new(:keyword, head.text, nil, toks, stop, true) if head.kind == :kw
  first_op = toks.index { |t| t.kind == :op }
  seg0 = first_op ? toks[0...first_op] : toks.reject { |t| t.kind == :kw }
  op0 = first_op ? toks[first_op].text : nil
  kind = first_op.nil? ? :simple : (op0 == '$' ? :chain : :infix)
  mapper = nil
  if head.kind == :id && (first_op.nil? || op0 == '$')
    base = head.text.split('.').last
    if MAPPERS.key?(base) && (seg0.size > 1 || op0 == '$')
      mapper = head
    elsif LIFTS.include?(head.text) && seg0.size == 1 && op0 == '$'
      rest = toks[(first_op + 1)..]
      nxt = rest.index { |t| t.kind == :op }
      seg1 = nxt ? rest[0...nxt] : rest.reject { |t| t.kind == :kw }
      h2 = seg1[0]
      mapper = h2 if h2 && h2.kind == :id && MAPPERS.key?(h2.text.split('.').last) && (seg1.size > 1 || (nxt && rest[nxt].text == '$'))
    elsif LIFTS.include?(head.text) && seg0.size == 2 && seg0[1].kind == :group && seg0[1].text.start_with?('(') && first_op.nil?
      inner, = lex_top(seg0[1].text[1...-1])
      if inner.any? && inner[0].kind == :id && MAPPERS.key?(inner[0].text.split('.').last)
        iop = inner.index { |t| t.kind == :op }
        if (iop.nil? && inner.size > 1) || (iop && inner[iop].text == '$')
          mapper = Tok.new(:id, inner[0].text, seg0[1].pos + 1 + inner[0].pos)
        end
      end
    end
  end
  Shape.new(mapper ? :mapper : kind, head.text, mapper, toks, stop, has_kw)
end

# --- import facts of a file --------------------------------------------
Import = Struct.new(:line_no, :qualified, :mod, :as, :items, :hiding, :text, :nlines)
def parse_imports(lines)
  imps = []
  lines.each_with_index do |l, k|
    next unless l =~ /\A\s*import\s/
    text = l.chomp
    j = k + 1
    while text.count('(') > text.count(')') && j < lines.size
      text += ' ' + lines[j].strip
      j += 1
    end
    m = text.match(/\A\s*import\s+(?:"[^"]*"\s+)?(qualified\s+)?([A-Z][\w.]*)\s*(qualified\s+)?(?:as\s+([A-Z][\w.]*)\s*)?(hiding\s*)?(\((.*)\))?\s*(?:--.*)?\z/m)
    next unless m
    items = m[7] ? m[7].split(/,(?![^()]*\))/).map(&:strip).reject(&:empty?) : nil
    imps << Import.new(k + 1, !(m[1] || m[3]).nil?, m[2], m[4], items, !m[5].nil?, text, j - k)
  end
  imps
end

EXPORTS = {
  'Prelude' => %w[mapM mapM_ sequence sequence_ traverse sequenceA],
  'Control.Monad' => %w[mapM mapM_ forM forM_ sequence sequence_ replicateM replicateM_ zipWithM zipWithM_ foldM foldM_ void forever when unless],
  'Control.Monad.Extra' => %w[mapM mapM_ forM forM_ sequence sequence_ replicateM replicateM_ zipWithM zipWithM_ foldM foldM_ void forever when unless],
  'Data.Foldable' => %w[mapM_ forM_ sequence_ traverse_ for_ sequenceA_],
  'Data.Traversable' => %w[traverse sequenceA mapM sequence for forM],
  'Data.Functor' => %w[void],
  'Text.Parsec' => %w[many many1 skipMany skipMany1],
  'Text.Parsec.Prim' => %w[many skipMany],
  'Text.Parsec.Combinator' => %w[many1 skipMany1],
  'Text.ParserCombinators.Parsec' => %w[many many1 skipMany skipMany1],
  'Text.ParserCombinators.Parsec.Prim' => %w[many skipMany],
  'Text.ParserCombinators.Parsec.Combinator' => %w[many1 skipMany1],
  'Text.Pandoc.Parsing' => %w[many many1 skipMany skipMany1],
  'Text.Pandoc.Readers.Org.Parsing' => %w[skipMany1], # re-exports a selection; skipMany is not in it
  'Text.Megaparsec' => %w[many skipMany],
  'Control.Applicative' => %w[many]
}.freeze

def item_names(items)
  items.map { |it| it.sub(/\A\(|\)\z/, '').sub(/\(.*\)\z/, '').sub(/\A(type|pattern)\s+/, '').strip }
end

# code text of a line: comments and string contents removed
def code_of(line)
  l = line.sub(/--(?![!#$%&*+.\/<=>?@\\^|~:]).*\z/m, '')
  l.gsub(/"(?:\\.|[^"\\])*"/, '""')
end

# occurrences of a bare name in the file's code outside import lines
def uses_of(lines, imps, name)
  skip = Set.new
  imps.each { |i| (i.line_no...(i.line_no + i.nlines)).each { |k| skip << k } }
  re = /(?<![\w'.])#{Regexp.escape(name)}(?![\w'])/
  count = 0
  lines.each_with_index do |l, k|
    next if skip.include?(k + 1) || l =~ /\A\s*import\s/ || l =~ /\A\s*foreign\s+import/
    count += code_of(l).scan(re).size
  end
  count
end

# where a name comes from, or could: [:scope, why], [:add, import], [:none]
def availability(imps, lines, qual, name)
  if qual
    imp = imps.reverse.find { |i| (i.as || i.mod) == qual }
    return [:none] unless imp
    return [:scope, 'listed'] if imp.items && !imp.hiding && item_names(imp.items).include?(name)
    return [:scope, "whole #{imp.mod}"] if imp.items.nil? && EXPORTS.fetch(imp.mod, []).include?(name)
    return [:scope, "whole #{imp.mod}"] if imp.hiding && EXPORTS.fetch(imp.mod, []).include?(name) && !item_names(imp.items).include?(name)
    return [:add, imp] if imp.items && !imp.hiding && EXPORTS.fetch(imp.mod, []).include?(name)
    return [:none]
  end
  return [:scope, 'listed'] if imps.any? { |i| !i.qualified && i.items && !i.hiding && item_names(i.items).include?(name) }
  if (w = imps.find { |i| !i.qualified && i.items.nil? && EXPORTS.fetch(i.mod, []).include?(name) })
    return [:scope, "whole #{w.mod}"]
  end
  if (w = imps.find { |i| !i.qualified && i.hiding && EXPORTS.fetch(i.mod, []).include?(name) && !item_names(i.items).include?(name) })
    return [:scope, "whole #{w.mod}"]
  end
  return [:scope, 'used'] if uses_of(lines, imps, name).positive?
  # the last import with a list (the author's, after the fork's preamble)
  imp = imps.reverse.find { |i| !i.qualified && i.items && !i.hiding && EXPORTS.fetch(i.mod, []).include?(name) }
  return [:add, imp] if imp
  [:none]
end

# --- style at HEAD -----------------------------------------------------
def pkg_dir(path)
  case path
  when %r{\A(external-packages/projects/[^/]+/vendored/[^/]+)/} then Regexp.last_match(1)
  when %r{\A(external-packages/projects/[^/]+/[^/]+)/} then Regexp.last_match(1)
  when %r{\A(external-packages/vendored/[^/]+)/} then Regexp.last_match(1)
  when %r{\A(external-packages/(?:hledger|pandoc|commonmark-hs|hslua)/[^/]+)/} then Regexp.last_match(1)
  when %r{\A(external-packages/[^/]+)/} then Regexp.last_match(1)
  when %r{\A(libraries/[^/]+)/} then Regexp.last_match(1)
  when %r{\Atestsuite/} then File.dirname(path)
  when %r{\Anofib/} then 'nofib'
  when %r{\A(utils/[^/]+)/} then Regexp.last_match(1)
  else File.dirname(path)
  end
end

def style_counts(text_lines)
  v = 0
  b = 0
  text_lines.each do |l|
    next if l =~ /\A\s*import\s/ || l =~ /\A\s*foreign\s+import/
    c = code_of(l)
    v += 1 if c =~ /(?<![\w'.])void(?![\w'])/
    b += 1 if c =~ /(?<![\w'])_\s*<-\s/
  end
  [v, b]
end

def file_style(path)
  head = `git show HEAD:#{path} 2>/dev/null`.force_encoding('UTF-8').scrub('?')
  return nil if head.empty?
  v, b = style_counts(head.lines)
  v.positive? ? :void : (b.positive? ? :bind : nil)
end

PKG_STYLE = {}
def pkg_style(dir)
  PKG_STYLE[dir] ||= begin
    files = `git ls-tree -r --name-only HEAD -- #{dir}`.lines.map(&:chomp).select { |f| f =~ /\.(hs|lhs|hsc)\z/ }
    v = 0
    b = 0
    files.each do |f|
      t = `git show HEAD:#{f} 2>/dev/null`.force_encoding('UTF-8').scrub('?')
      dv, db = style_counts(t.lines)
      v += dv
      b += db
    end
    [v > b ? :void : (b.positive? ? :bind : nil), v, b]
  end
end

# --- decisions ---------------------------------------------------------
Decision = Struct.new(:form, :reason, :target, :add_to)

# a mapper name the file defines itself (ShellCheck's `for`) is not the
# library function
def defined_locally?(lines, name)
  re = /\A\s*#{Regexp.escape(name)}\s+(::|(?:[\w'(\[]\S*\s+)*=(?!=))/
  lines.any? { |l| l =~ re }
end

def decide(shape, imps, lines, path)
  if shape.kind == :mapper && !shape.mapper.text.include?('.') && defined_locally?(lines, shape.mapper.text)
    shape = Shape.new(shape.toks.index { |t| t.kind == :op } ? :chain : :simple, shape.head, nil, shape.toks, shape.stop, shape.has_kw)
  end
  if shape.kind == :mapper
    head = shape.mapper.text
    qual, base = head.include?('.') ? [head.sub(/\.[^.]*\z/, ''), head.split('.').last] : [nil, head]
    [MAPPERS[base], FALLBACK[MAPPERS[base]]].compact.each do |target|
      av = availability(imps, lines, qual, target)
      case av[0]
      when :scope then return Decision.new(target, "#{target} #{av[1]}", target, nil)
      when :add then return Decision.new(target, "#{target} added to import #{av[1].mod} line #{av[1].line_no}", target, av[1])
      end
    end
  end
  fs = file_style(path)
  ps = pkg_style(pkg_dir(path))
  style = fs || ps[0]
  av = availability(imps, lines, nil, 'void')
  case style
  when :void
    case av[0]
    when :scope then Decision.new('void', "#{fs ? 'file' : 'package'} style; void #{av[1]}", nil, nil)
    when :add then Decision.new('void', "#{fs ? 'file' : 'package'} style; void added to import #{av[1].mod} line #{av[1].line_no}", nil, av[1])
    else Decision.new('keep', "#{fs ? 'file' : 'package'} style void, but no import to take it", nil, nil)
    end
  when :bind
    Decision.new('keep', "#{fs ? 'file' : 'package'} style _ <-", nil, nil)
  else
    av[0] == :scope ? Decision.new('void', "no style; void #{av[1]}", nil, nil) : Decision.new('keep', 'no style; void not in scope', nil, nil)
  end
end

# --- inventory ---------------------------------------------------------
def inventory(out)
  sites = sites_from_diff
  rows = []
  by_file = sites.group_by(&:first)
  by_file.sort.each do |path, ss|
    lines = File.binread(path).force_encoding('UTF-8').split(/(?<=\n)/)
    imps = parse_imports(lines)
    ss.each do |(_, ln, col)|
      line = lines[ln - 1]
      unless line && line[col, 5] == '_ <- '
        warn "#{path}:#{ln}:#{col}: not a site in the tree: #{line.to_s.chomp}"
        next
      end
      text, cont = statement_text(lines, ln, col)
      shape = classify(text)
      d = decide(shape, imps, lines, path)
      head = shape.mapper ? shape.mapper.text : shape.head.to_s
      rows << [path, ln, col, shape.kind, head, cont.empty? ? 'one' : "multi#{cont.size}", d.form, d.reason, text.lines.first.to_s.chomp]
    end
  end
  File.write(out, rows.map { |r| r.join("\t") + "\n" }.join)
  puts "#{rows.size} sites in #{by_file.size} files"
  puts '--- form'
  rows.group_by { |r| r[6] }.sort_by { |_, v| -v.size }.each { |k, v| puts "  #{k}: #{v.size}" }
  puts '--- reason (counts)'
  rows.group_by { |r| r[7].sub(/ line \d+/, '') }.sort_by { |_, v| -v.size }.each { |k, v| puts "  #{k}: #{v.size}" }
  puts '--- shape x form'
  rows.group_by { |r| [r[3], r[6]] }.sort_by { |k, v| [-v.size, k.to_s] }.each { |k, v| puts "  #{k[0]} -> #{k[1]}: #{v.size}" }
  puts '--- package styles used'
  PKG_STYLE.sort.each { |d, (s, v, b)| puts "  #{d}: #{s.inspect} (void #{v}, _<- #{b})" }
end

# --- apply -------------------------------------------------------------
def shift_cont(lines, cont, delta)
  cont.each do |j|
    l = lines[j]
    w = indent_width(l)
    lines[j] = (' ' * (w + delta)) + l.lstrip
  end
end

def add_item(lines, imp, name)
  k = imp.line_no - 1
  l = lines[k]
  return false unless (m = l.match(/\A(\s*import\s+(?:"[^"]*"\s+)?(?:qualified\s+)?[A-Z][\w.]*\s*(?:qualified\s+)?(?:as\s+[A-Z][\w.]*\s*)?(?:hiding\s*)?)\(\s*/))
  if l =~ /\A\s*import[^(]*\(\s*\)/
    lines[k] = l.sub(/\(\s*\)/, "(#{name})")
  else
    lines[k] = m[1] + '(' + name + ', ' + l[m[0].size..]
  end
  true
end

def drop_item(lines, imp, name)
  (imp.line_no - 1...imp.line_no - 1 + imp.nlines).each do |k|
    l = lines[k]
    esc = Regexp.escape(name)
    [/,\s*(?<![\w'.])#{esc}(?![\w'])(?=\s*[,)])/, /(?<![\w'.])#{esc}(?![\w'])\s*,\s*/, /\(\s*#{esc}\s*\)/].each do |re|
      next unless l =~ re
      lines[k] = l.sub(re) { |mt| mt.start_with?('(') ? '()' : '' }.sub(/(?<=[\w'])\(\s*\)/, '')
      return true
    end
  end
  false
end

def apply(inv, dry)
  rows = File.readlines(inv).map { |l| l.chomp.split("\t", 9) }
  forms = []
  log = []
  rows.group_by { |r| r[0] }.sort.each do |path, rs|
    lines = File.binread(path).force_encoding('UTF-8').split(/(?<=\n)/)
    imps = parse_imports(lines)
    adds = {} # import line_no => names
    renamed = Hash.new(0) # plain mapper name => count renamed
    rs.sort_by { |r| [-r[1].to_i, -r[2].to_i] }.each do |r|
      ln = r[1].to_i
      col = r[2].to_i
      form = r[6]
      line = lines[ln - 1]
      raise "#{path}:#{ln}:#{col}: not a site: #{line}" unless line[col, 5] == '_ <- '
      if form == 'keep'
        forms << [path, ln, col, 'keep']
        next
      end
      text, cont = statement_text(lines, ln, col)
      shape = classify(text)
      before = line.chomp
      if form == 'void'
        if cont.empty? && !shape.has_kw && shape.kind != :chain && shape.stop != 0
          ends = shape.toks.map(&:stop).max
          expr = text[0...ends]
          trailing = text[ends..].to_s
          new = shape.toks.size == 1 && shape.toks[0].kind != :op ? "void #{expr}" : "void (#{expr})"
          lines[ln - 1] = line[0, col] + new + trailing
        else
          lines[ln - 1] = line[0, col] + 'void $ ' + line[(col + 5)..]
          shift_cont(lines, cont, 2)
        end
        if r[7] =~ /added to import \S+ line (\d+)/
          (adds[Regexp.last_match(1).to_i] ||= Set.new) << 'void'
        end
      else
        raise "#{path}:#{ln}: not a mapper site any more: #{text.lines.first}" unless shape.kind == :mapper
        tok = shape.mapper
        qual = tok.text.include?('.') ? tok.text.sub(/\.[^.]*\z/, '') + '.' : ''
        base = tok.text.split('.').last
        target = form
        off = col + 5 + tok.pos
        raise "#{path}:#{ln}: token mismatch at #{off}: #{line[off, tok.text.size].inspect}" unless line[off, tok.text.size] == tok.text
        l2 = line[0, off] + qual + target + line[(off + tok.text.size)..]
        lines[ln - 1] = l2[0, col] + l2[(col + 5)..]
        shift_cont(lines, cont, target.size - base.size - 5)
        renamed[base] += 1
        if r[7] =~ /added to import \S+ line (\d+)/
          (adds[Regexp.last_match(1).to_i] ||= Set.new) << target
        end
      end
      forms << [path, ln, col, form]
      log << "#{path}:#{ln}:#{col}\n  - #{before}\n  + #{lines[ln - 1].chomp}"
    end
    # import edits: additions, then the plain names no longer used
    adds.each do |line_no, names|
      imp = imps.find { |i| i.line_no == line_no } or raise "#{path}: import line #{line_no}"
      names.sort.each do |nm|
        next if item_names(imp.items).include?(nm)
        add_item(lines, imp, nm) or raise "#{path}:#{line_no}: cannot add #{nm}"
        log << "#{path}:#{line_no}: + #{nm} in import #{imp.mod}"
      end
    end
    imps2 = parse_imports(lines)
    renamed.each_key do |plain|
      next if uses_of(lines, imps2, plain).positive?
      imps2.select { |i| !i.qualified && i.items && !i.hiding && item_names(i.items).include?(plain) }.each do |imp|
        drop_item(lines, imp, plain) or raise "#{path}:#{imp.line_no}: cannot drop #{plain}"
        log << "#{path}:#{imp.line_no}: - #{plain} from import #{imp.mod}"
      end
    end
    File.binwrite(path, lines.join) unless dry
  end
  File.write(inv.sub(/\.tsv\z/, '') + '.forms.tsv', forms.map { |f| f.join("\t") + "\n" }.join) unless dry
  puts log.join("\n")
  puts "--- #{forms.size} sites: #{forms.map(&:last).tally.sort_by { |_, n| -n }.map { |k, n| "#{k} #{n}" }.join(', ')}#{dry ? ' (dry)' : ''}"
end

# undo a mapper rename whose application was not the whole statement (an
# operator other than `$` follows it at depth 0: the discarded value is
# the chain's, not the mapper's); the site is `_ <- e` again
def unmap(forms_file)
  rows = File.readlines(forms_file).map { |l| l.chomp.split("\t") }
  n = 0
  rows.group_by(&:first).sort.each do |path, rs|
    lines = File.binread(path).force_encoding('UTF-8').split(/(?<=\n)/)
    changed = false
    rs.reject { |r| %w[void keep].include?(r[3]) }.sort_by { |r| [-r[1].to_i, -r[2].to_i] }.each do |r|
      ln = r[1].to_i
      col = r[2].to_i
      target = r[3]
      text, cont = statement_text(lines, ln, col, 0)
      toks, = lex_top(text)
      first_op = toks.index { |t| t.kind == :op }
      next if first_op.nil? || toks[first_op].text == '$'
      tok = toks.find { |t| t.kind == :id && t.text.split('.').last == target } or raise "#{path}:#{ln}: no #{target} token"
      base = MAPPERS.key(target) || FALLBACK.key(target) && MAPPERS.key(FALLBACK.key(target)) or raise "#{path}:#{ln}: plain name of #{target}"
      line = lines[ln - 1]
      off = col + tok.pos
      raise "#{path}:#{ln}: token mismatch" unless line[off, tok.text.size] == tok.text
      qual = tok.text.include?('.') ? tok.text.sub(/\.[^.]*\z/, '') + '.' : ''
      l2 = line[0, off] + qual + base + line[(off + tok.text.size)..]
      lines[ln - 1] = l2[0, col] + '_ <- ' + l2[col..]
      shift_cont(lines, cont, 5 - (target.size - base.size))
      puts "#{path}:#{ln}: #{lines[ln - 1].strip}"
      changed = true
      n += 1
    end
    File.binwrite(path, lines.join) if changed
  end
  puts "#{n} renames undone"
end

case ARGV[0]
when 'unmap' then unmap(ARGV[1] || abort('FORMS.tsv'))
when 'inventory'
 then inventory(ARGV[1] || abort('OUT.tsv'))
when 'apply'
  dry = ARGV.delete('--dry')
  apply(ARGV[1] || abort('OUT.tsv'), dry)
else abort 'revisit-db.rb inventory OUT.tsv | apply OUT.tsv [--dry]'
end
