#!/usr/bin/env ruby
# frozen_string_literal: true
# Deletes the declarations tools/dead/weed.rb found, for one class.
#
# weeder names a declaration by module and gives its binding's line. Per
# declaration: its equations (consecutive column-0 lines starting with the
# name, with their indented continuations and where-blocks) or its type
# declaration (`type T`, `data T`, `newtype T` and the indented lines after
# it), its signature anywhere in the module (or its name alone in a
# multi-name signature), the comment block directly above, the pragmas
# naming it, the same in the module's hs-boot file, and its entries in the
# export lists of its module and of the modules that import its module, and
# in the import item and hiding lists of imports of its module. An import
# left with no item goes.
#
# A declaration of another shape (a tuple or a list pattern binding, an
# infix definition) is printed for a hand edit, and so is a span that would
# take a column-0 line naming something else. The diff is read by hand
# afterwards; the build finds what this misses.
#
# Usage: ruby tools/dead/weed-delete.rb TSV CLASS
require 'set'

ROOT = File.expand_path('../..', __dir__)
Dir.chdir(ROOT)
tsv, cls = ARGV
abort 'usage: weed-delete.rb TSV CLASS' unless cls

Decl = Struct.new(:mod, :name, :file, :line)
decls = File.readlines(tsv).map { |l| l.chomp.split("\t") }
            .select { |r| r[0] == cls && r[1] == 'source' }
            .map { |r| f, ln = r[4].split(':'); Decl.new(r[2], r[3], f, ln.to_i) }

PRAGMA_OPEN = /\A\{-#\s*(INLINE|INLINABLE|INLINEABLE|NOINLINE|OPAQUE|SPECIALI[SZ]E|SCC|DEPRECATED|WARNING)\b\s*(?:\[[^\]]*\]\s*)?(?:\()?([^\s()]+)/
TYPE_DECL = /\A(?:type|data|newtype)\s+(?:family\s+)?/

def starts_with_name?(line, name)
  return false unless line.start_with?(name)
  rest = line[name.size]
  rest.nil? || rest !~ /[\w']/
end

def op?(name) = name !~ /\A[A-Za-z_]/

# the signature line indices naming `name` (column 0, before `::`)
def signatures(lines, name)
  lines.each_index.select do |i|
    l = lines[i]
    next false unless l =~ /\A[a-z_(]/
    # `f` alone on its line, the `::` opening the next
    # (a comment may follow the name)
    next l.sub(/\s--.*/, '').strip.delete_prefix('(').delete_suffix(')') == name if !l.include?('::') && lines[i + 1].to_s =~ /\A\s+::/
    next false unless l.include?('::')
    head = l.split('::', 2).first
    head.split(',').map { |x| x.strip.delete_prefix('(').delete_suffix(')') }.include?(name)
  end
end

def name_token(name)
  e = Regexp.escape(name)
  name =~ /\A[A-Za-z_]/ ? "(?:`#{e}`|\\(#{e}\\)|(?<![\\w'`])#{e}(?![\\w'`]))" : "(?<![!#$%&*+./<=>?@\\\\^|~:-])\\(?#{e}\\)?(?![!#$%&*+./<=>?@\\\\^|~:-])"
end

# A signature whose names run over several column-0-and-indented lines
# before the `::`, naming `name`: [first, last line, number of names].
def multiline_signature(lines, name)
  tok = /\A#{name_token(name)}\z/
  lines.each_index do |i|
    next unless lines[i] =~ /\A[a-z_(]/ && lines[i] !~ /::|=/
    k = i + 1
    k += 1 while k < lines.size && lines[k] =~ /\A[ \t]+\S/ && !lines[k].include?('::')
    next unless k < lines.size && lines[k] =~ /\A[ \t]+\S/
    names = (lines[i...k].join + lines[k].split('::', 2).first).split(',').map(&:strip).reject(&:empty?)
    next unless names.all? { |n| n =~ /\A\(?[^\s()]+\)?\z/ }
    return [i, k, names.size] if names.any? { |n| n.match?(tok) }
  end
  nil
end

# A fixity declaration naming `name`, with its indented lines.
def fixity(lines, name)
  tok = /#{name_token(name)}/
  lines.each_index do |i|
    next unless lines[i] =~ /\Ainfix[lr]?\b/
    k = continuation(lines, i)
    text = lines[i..k].join.sub(/\Ainfix[lr]?\s*\d*/, '')
    next unless text.match?(tok)
    return [i, k, text.split(',').map(&:strip).reject(&:empty?).size]
  end
  nil
end

# `name` out of a comma-separated list (lines of a signature or a fixity
# declaration), with one comma; a list that lost its head starts at the
# name after it
def drop_name(text, name)
  t = name_token(name)
  out = text.sub(/#{t}\s*,[ \t]*/, '')
  out = out.sub(/[ \t]*,\s*#{t}/, '') if out == text
  # no line it emptied, and the declaration still at column 0
  out.gsub(/[ \t]+\n/, "\n").gsub(/^\n/, '').sub(/\A[ \t]*,?[ \t]*/, '')
end

# the indented lines (and blank lines between them) after index i
def continuation(lines, i)
  j = i + 1
  j += 1 while j < lines.size && (lines[j] =~ /\A[ \t]+\S/ || (lines[j].strip.empty? && lines[j + 1].to_s =~ /\A[ \t]+\S/))
  j - 1
end

# the comment block directly above index i: `--` lines after the last
# separator line, or a `{-| ... -}` or `{- ... -}` block ending right above
def comment_above(lines, i)
  j = i - 1
  if j >= 0 && lines[j] =~ /-\}\s*\z/ && lines[j] !~ /\{-#/
    k = j
    k -= 1 while k.positive? && lines[k] !~ /\A\{-/
    return lines[k] =~ /\A\{-/ ? (k..j).to_a : []
  end
  block = []
  while j >= 0 && lines[j] =~ /\A--/
    # a separator, or the `-----}` that closes a block comment
    break if lines[j] =~ /\A-{3,}\s*\z|\A-- [=*-]{3,}|-\}\s*\z/
    block.unshift(j)
    j -= 1
  end
  block
end

hand = []
by_file = decls.group_by(&:file)
killed_names = Hash.new { |h, k| h[k] = Set.new } # module -> names deleted
origin = {} # [module, name] -> the module that defined it

edit_decls = lambda do |file, ds, boot|
  lines = File.readlines(file)
  kill = Set.new
  ds.each do |d|
    name = d.name
    type = name =~ /\A[A-Z]/
    starts = if boot
               lines.each_index.select { |i| type ? lines[i] =~ /#{TYPE_DECL}#{Regexp.escape(name)}\b/ : false }
             else
               [d.line - 1]
             end
    if !boot
      l = lines[d.line - 1].to_s
      ok = type ? l =~ /#{TYPE_DECL}#{Regexp.escape(name)}\b/ : (!op?(name) && starts_with_name?(l, name))
      unless ok
        hand << "#{file}:#{d.line}: #{d.mod}.#{name}: #{l.strip[0, 70]}"
        next
      end
    end
    span = Set.new
    starts.each do |s|
      i = s
      if type
        last = continuation(lines, i)
        # a type family goes with its instances
        lines.each_index do |j|
          span.merge(j..continuation(lines, j)) if lines[j] =~ /\Atype\s+instance\s+#{Regexp.escape(name)}\b/
        end
      else
        last = i
        loop do
          last = continuation(lines, last)
          nxt = last + 1
          # blank lines and comments may separate equations
          nxt += 1 while nxt < lines.size && (lines[nxt].strip.empty? || (lines[nxt] =~ /\A--/ && lines[nxt] !~ /-\}\s*\z/))
          break unless nxt < lines.size && starts_with_name?(lines[nxt], name) && !lines[nxt].include?('::')
          last = nxt
        end
      end
      span.merge(i..last)
    end
    first = span.min
    unless type
      signatures(lines, name).each do |si|
        head, rest = lines[si].split('::', 2)
        # a name alone on its line has its `::` on the next
        names = rest ? head.split(',').map(&:strip) : [name]
        if names.size > 1
          lines[si] = "#{names.reject { |x| x.delete_prefix('(').delete_suffix(')') == name }.join(', ')} ::#{rest}"
        else
          span.merge(si..continuation(lines, si))
          first = si if first.nil? || si < first
        end
      end
      # a name list running over several lines before its `::`, and the
      # fixity declarations naming it
      [multiline_signature(lines, name), fixity(lines, name)].compact.each do |a, b, count|
        if count > 1
          # edit the declaration's text whole, since the comma can be on
          # another line, and put it back over the same lines
          new = drop_name(lines[a..b].join, name).lines
          (a..b).each_with_index do |j, k|
            lines[j] = new[k] || ''
            span << j if lines[j].strip.empty?
          end
        else
          span.merge(a..continuation(lines, b))
        end
      end
    end
    next if first.nil?
    # the comments between a signature and its equations
    span.to_a.sort.each_cons(2) do |a, b|
      gap = ((a + 1)...b).to_a
      span.merge(gap) if gap.any? && gap.all? { |i| lines[i] =~ /\A\s*(--|$)/ && lines[i] !~ /-\}\s*\z/ }
    end
    span.merge(comment_above(lines, first))
    lines.each_with_index do |l, i|
      next unless (m = l.match(PRAGMA_OPEN)) && m[2] == name
      j = i
      j += 1 while j < lines.size && lines[j] !~ /#-\}/
      span.merge(i..j)
    end
    bad = span.select do |i|
      l = lines[i]
      l =~ /\A[^\s#-]/ && !starts_with_name?(l, name) && l !~ /#{TYPE_DECL}#{Regexp.escape(name)}\b/ &&
        !signatures(lines, name).include?(i) && l !~ /\A\{-/ && l !~ /-\}\s*\z/ && l !~ /\Ainfix/ &&
        l !~ /\Atype\s+instance\s+#{Regexp.escape(name)}\b/
    end
    if bad.any?
      hand << "#{file}:#{d.line}: #{d.mod}.#{name}: span takes #{bad.map { |i| i + 1 }.join(',')}"
      next
    end
    kill.merge(span)
    killed_names[d.mod] << name
    origin[[d.mod, name]] = d.mod
  end
  out = lines.each_with_index.reject { |_, i| kill.include?(i) }.map(&:first).join
  out.gsub!(/\n{4,}/, "\n\n\n")
  out.sub!(/\n+\z/, "\n")
  File.write(file, out)
end

by_file.each do |f, ds|
  edit_decls.(f, ds, false)
  boot = f.sub(/\.hs\z/, '.hs-boot')
  edit_decls.(boot, ds.select { |d| killed_names[d.mod].include?(d.name) }, true) if File.file?(boot)
end

# --- export, import and hiding lists --------------------------------------

def item_re(n)
  e = Regexp.escape(n)
  pre = n =~ /\A[A-Za-z_]/ ? "(?<![\\w'.])#{e}(?![\\w'])" : "\\(\\s*#{e}\\s*\\)"
  /(?:\b(?:type|data|pattern)\s+)?#{pre}(?:\s*\(\s*\.\.\s*\))?/
end

def drop_items(text, names)
  t = text.dup
  names.each do |n|
    item = item_re(n).source
    # a line of the name alone, a comment after it included
    t.gsub!(/^[ \t]*#{item}[ \t]*,[ \t]*(?:--[^\n]*)?\n/, '')
    t.gsub!(/^[ \t]*,[ \t]*#{item}[ \t]*(?:--[^\n]*)?\n/, '')
    # the first item with a comment, the next item's comma below it
    t.gsub!(/\(([ \t]*)#{item}[ \t]*(?:--[^\n]*)?\n[ \t]*,[ \t]*/) { "(#{Regexp.last_match(1)}" }
    t.gsub!(/#{item}\s*,[ \t]*/, '')
    t.gsub!(/,\s*#{item}(?=\s*[)\n,{-])/, '')
    t.gsub!(/\(\s*#{item}\s*\)/, '()')
    # the last item, its comma above comment lines
    t.gsub!(/,((?:\s*\n[ \t]*--[^\n]*)*\s*)#{item}(?=\s*\))/) { Regexp.last_match(1) }
  end
  return t if t == text

  # no trailing blanks where an item went, and no line left a lone comma
  t.gsub(/[ \t]+$/, '').gsub(/^[ \t]*,[ \t]*\n(?=[ \t]*,)/, '')
end

def module_of(file)
  file.sub(%r{\A(compiler|ghc)/}, '').sub(/\.(hs|hs-boot|lhs)\z/, '').tr('/', '.')
end

files = `git ls-files -- compiler ghc utils testsuite external-packages/weeder external-packages/hie-bios external-packages/doctest external-packages/vendored/ghc-tags-core`
          .lines.map(&:chomp).select { |f| f =~ /\.(hs|hs-boot|y|x|hsc|lhs)\z/ && File.file?(f) }
# an import declaration, its indented lines included, across blank lines
IMPORT = /^import\s+(?:\{-#\s*SOURCE\s*#-\}\s*)?(?:safe\s+)?(?:qualified\s+)?(?:"[^"]*"\s+)?([A-Z][\w.]*)[^\n]*(?:\n(?:[ \t]*\n)*[ \t]+[^\n]*)*/
# A module's exports as `Defining.Module.name`, from the build's interface
# file (a module's own names are unqualified there); nil without one.
IFACE_DIRS = %w[_build-lateccs/stage1/compiler/build _build-lateccs/stage1/ghc/build].freeze
GHC_BIN = '_build-lateccs/stage1/bin/ghc'
IFACES = {} # rubocop:disable Style/MutableConstant
def iface_exports(mod)
  return IFACES[mod] if IFACES.key?(mod)

  hi = IFACE_DIRS.map { |d| File.join(d, "#{mod.tr('.', '/')}.hi") }.find { |p| File.file?(p) }
  IFACES[mod] = hi && begin
    body = `#{GHC_BIN} --show-iface #{hi}`[/^exports:\n(.*?)^\S/m, 1].to_s
    body.split(/[\s{}]+/).reject(&:empty?).map do |x|
      x =~ /\A[A-Z][\w']*(\.[A-Z][\w']*)*\..+\z/ ? x : "#{mod}.#{x}"
    end.to_set
  end
end

# Edits the export, import and hiding lists for the names deleted so far;
# true if a file changed. A module whose export list loses a re-exported
# name re-exports it no longer, so its importers lose it too: the caller
# repeats until nothing changes.
def edit_lists(files, killed_names, origin)
  changed = false
  files.each do |f|
    s = File.binread(f).force_encoding('UTF-8')
    next unless s.valid_encoding?
    imported = s.scan(IMPORT).flatten.to_set
    own = module_of(f)
    relevant = killed_names.select { |m, _| m == own || imported.include?(m) }
    next if relevant.empty?
    orig = s.dup
    # export list: the module's own names, and re-exports of an imported
    # module's names
    if (m = s.match(/^module\s+[\w.]+\s*\(.*?\)\s*where\b/m))
      # a re-export goes only if the interface says it is the deleted
      # entity (a name can come from several imports)
      pairs = relevant.flat_map do |mod, ns|
        next ns.map { |n| [n, mod] } if mod == own

        exp = iface_exports(own)
        next [] unless exp

        ns.select { |n| exp.include?("#{origin[[mod, n]]}.#{n}") }.map { |n| [n, mod] }
      end
      new = drop_items(m[0], pairs.map(&:first).to_set)
      pairs.each do |n, mod|
        next unless mod != own && m[0].match?(item_re(n)) && !new.match?(item_re(n))

        killed_names[own] << n
        origin[[own, n]] = origin[[mod, n]]
      end
      s[m.begin(0)...m.end(0)] = new
    end
    edits = []
    s.to_enum(:scan, IMPORT).each do
      md = Regexp.last_match
      names = killed_names.fetch(md[1], nil)
      next if names.nil? || names.empty?
      t2 = drop_items(md[0], names)
      next if t2 == md[0]
      t2 = '' if t2 =~ /\A[^(]*\(\s*\)\s*\z/m && t2 !~ /hiding/
      t2 = t2.sub(/\s*hiding\s*\(\s*\)/, '') if t2 =~ /hiding\s*\(\s*\)/
      edits << [md.begin(0), md.end(0), t2]
    end
    edits.reverse_each do |a, b, t|
      if t.empty?
        b += 1 if s[b] == "\n"
      end
      s[a...b] = t
    end
    next if s == orig

    File.write(f, s)
    changed = true
  end
  changed
end

deleted = killed_names.values.sum(&:size)
modules = killed_names.size
nil while edit_lists(files, killed_names, origin)

puts "deleted: #{deleted} declarations in #{modules} modules"
puts "for a hand edit: #{hand.size}"
hand.each { |h| puts "  #{h}" }
