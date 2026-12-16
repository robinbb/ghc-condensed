#!/usr/bin/env ruby
# frozen_string_literal: true
#
# Rewrites the uses of the deleted partial list functions (head, tail, init
# and last) that hie-sites listed and collect.rb normalised, from the exact
# spans the HIE files gave: the identifier (with its qualifier) and, for an
# application or a `$` application, the argument. A saturated use becomes
# the NonEmpty function applied to the list through nonEmpty, with the
# error the function raised written out (style base), or through the
# compiler's expectNonEmpty, which panics as the compiler's HasCallStack
# proxies did (style compiler); an unsaturated use becomes the same as a
# composition in parentheses. An import or export item naming one of the
# four is deleted (a hiding clause or an item list left empty goes too).
# New imports go after the module's first import statement, which is the
# unconditional Prelude preamble here (the last may sit under CPP).
# The qualified NonEmpty import is the module's own alias when it has one,
# NE otherwise, and the names the replacement needs (maybe, error and (.),
# or expectNonEmpty) join the module's imports from their home when no
# import brings them in. Sites whose text does not end in the function name
# (a .hsc or CPP column shift) and sites of other kinds are listed for hand
# editing. Nested sites (last (init xs)) are applied innermost first, the
# enclosing site reading its argument as the inner ones left it, and a line
# left longer re-indents a layout block that a keyword after the site opens
# on the same line (case x of A -> .. with the other alternatives aligned
# under A).
#
#   ruby rewrite.rb --style base|compiler [--dry] [--include RE] \
#       [--exclude RE] SITES.tsv
#
# Reads the sites from SITES.tsv (collect.rb's columns: path module fn kind
# vL vC vEL vEC aL aC aEL aEC), edits the files in place and prints a
# report; --dry prints every replacement instead.
require 'optparse'

ROOT = '/home/anon/repos/robinbb/ghc-condensed'
style = 'base'
dry = false
includes = []
excludes = []
OptionParser.new do |o|
  o.on('--style S') { |s| style = s }
  o.on('--dry') { dry = true }
  o.on('--include RE') { |r| includes << Regexp.new(r) }
  o.on('--exclude RE') { |r| excludes << Regexp.new(r) }
end.parse!(ARGV)
sites_file = ARGV[0] or abort 'rewrite.rb --style base|compiler [--dry] SITES.tsv'
abort 'style base or compiler' unless %w[base compiler].include?(style)

Site = Struct.new(:path, :mod, :fn, :kind, :vl, :vc, :vel, :vec, :al, :ac, :ael, :aec)
by_file = Hash.new { |h, k| h[k] = [] }
File.foreach(sites_file) do |l|
  f = l.chomp.split("\t", -1)
  next if f.size < 12
  path = f[0]
  next if includes.any? && includes.none? { |r| path =~ r }
  next if excludes.any? { |r| path =~ r }
  by_file[path] << Site.new(path, f[1], f[2], f[3], *f[4..11].map { |x| x.empty? ? nil : x.to_i })
end

# GHC's column: 1-based, a tab jumps to the next multiple of 8 plus 1
def offset_of(lines, line_off, l, c)
  return nil if l < 1 || l > lines.size
  text = lines[l - 1]
  col = 1
  text.each_char.with_index do |ch, i|
    return line_off[l - 1] + i if col == c
    col = ch == "\t" ? ((col - 1) / 8 + 1) * 8 + 1 : col + 1
  end
  return line_off[l - 1] + text.length if col == c || c > col
  nil
end

def atomic?(s)
  s = s.strip
  return true if s =~ /\A[A-Za-z_][A-Za-z0-9_'.#]*\z/ || s =~ /\A\d[0-9A-Za-z_.#]*\z/ ||
                 s =~ /\A"(?:[^"\\]|\\.)*"#?\z/ || s =~ /\A'(?:[^'\\]|\\.)*'#?\z/
  if s.start_with?('(', '[')
    open = s[0]
    close = open == '(' ? ')' : ']'
    depth = 0
    s.each_char.with_index do |ch, i|
      depth += 1 if ch == open
      depth -= 1 if ch == close
      return i == s.length - 1 if depth.zero?
    end
  end
  false
end

# the import statements of a module: first and last line (0-based) and the
# parsed fields; the prefix is the line's lead (indentation, or a bird
# track in a literate file, where only code lines count) and the suffix a
# semicolon under explicit braces
Import = Struct.new(:first, :last, :qualified, :mod, :as, :hiding, :items, :prefix, :suffix)
IMPORT_LINE = /\A(>\s*|\s*)import\b/
def parse_imports(lines)
  imports = []
  bird = lines.any? { |l| l.start_with?('>') } && lines.none? { |l| l =~ /\A\s*import\b/ }
  i = 0
  depth_c = 0 # block comments and pragmas ({- -}) open across lines
  while i < lines.size
    line = lines[i]
    if bird && !line.start_with?('>')
      i += 1
      next
    end
    if depth_c > 0 || line !~ IMPORT_LINE
      depth_c += line.scan('{-').size - line.scan('-}').size
      depth_c = 0 if depth_c < 0
      i += 1
      next
    end
    prefix = Regexp.last_match(1) || ''
    suffix = line =~ /;\s*(--.*)?$/ ? ';' : ''
    stmt = line.chomp
    j = i
    depth = stmt.count('(') - stmt.count(')')
    while j + 1 < lines.size
      nxt = lines[j + 1]
      body = nxt.sub(/\A>\s?/, '')
      more = depth > 0 || (body =~ /\A\s+(\(|hiding\b|as\b|qualified\b)/ && depth.zero? && !stmt.include?('('))
      break unless more
      j += 1
      stmt += ' ' + body.chomp
      depth += body.count('(') - body.count(')')
    end
    text = stmt.sub(/\A(>\s*|\s*)import\s+/, '').sub(/;\s*(--.*)?\z/, '')
    text = text.sub(/--.*\z/, '') unless text.include?('(')
    qualified = false
    if text =~ /\Aqualified\s+/
      qualified = true
      text = text.sub(/\Aqualified\s+/, '')
    end
    text = text.sub(/\A"[^"]*"\s+/, '') # package import
    mod = text[/\A[A-Z][A-Za-z0-9_.]*/]
    if mod.nil?
      i += 1
      next
    end
    text = text[mod.length..].to_s
    if text =~ /\A\s+qualified\b/
      qualified = true
      text = text.sub(/\A\s+qualified\b/, '')
    end
    as = nil
    if text =~ /\A\s+as\s+([A-Z][A-Za-z0-9_.]*)/
      as = Regexp.last_match(1)
      text = text.sub(/\A\s+as\s+[A-Z][A-Za-z0-9_.]*/, '')
    end
    hiding = false
    if text =~ /\A\s+hiding\b/
      hiding = true
      text = text.sub(/\A\s+hiding\b/, '')
    end
    items = nil
    items = Regexp.last_match(1) if text =~ /\A\s*\((.*)\)\s*(--.*)?\z/m
    imports << Import.new(i, j, qualified, mod, as, hiding, items, prefix, suffix)
    i = j + 1
  end
  imports
end

def items_of(items)
  return [] if items.nil?
  out = []
  depth = 0
  cur = +''
  items.each_char do |ch|
    case ch
    when '(' then depth += 1; cur << ch
    when ')' then depth -= 1; cur << ch
    when ','
      if depth.zero?
        out << cur
        cur = +''
      else
        cur << ch
      end
    else cur << ch
    end
  end
  out << cur
  out.map { |x| x.gsub(/--.*$/, '').strip }.reject(&:empty?)
end

PRELUDES = /(\A|\.)(Prelude|Protolude|Relude|Universum|ClassyPrelude|BasePrelude|Foundation|Intro|RIO)\z/
def in_scope?(imports, name, homes, preludes = true)
  imports.any? do |im|
    next false if im.qualified
    names = items_of(im.items)
    if im.items.nil?
      homes.include?(im.mod) || (preludes && im.mod =~ PRELUDES)
    elsif im.hiding
      (homes.include?(im.mod) || (preludes && im.mod =~ PRELUDES)) && !names.include?(name)
    else
      names.include?(name)
    end
  end
end

# the module's alias for Data.List.NonEmpty, or one to add
def ne_alias(imports)
  ne = imports.find { |im| im.qualified && %w[Data.List.NonEmpty GHC.Data.List.NonEmpty].include?(im.mod) }
  return [ne.as || ne.mod, false] if ne
  taken = imports.map(&:as).compact
  alias_name = %w[NE NEL NonEmptyList].find { |a| !taken.include?(a) }
  [alias_name, true]
end

report = []
counts = Hash.new(0)
by_file.sort.each do |path, sites|
  full = File.join(ROOT, path)
  unless File.file?(full)
    report << "#{path}: missing"
    next
  end
  text = File.binread(full)
  text.force_encoding('UTF-8')
  text.force_encoding('ISO-8859-1') unless text.valid_encoding?
  lines = text.lines
  line_off = [0]
  lines.each { |l| line_off << line_off[-1] + l.length }
  imports = parse_imports(lines)
  alias_name, add_ne = ne_alias(imports)
  edits = [] # [start, end, replacement (a string, or a lambda on the argument text), label, argument start]
  needs_ne = false
  needs_dot = false
  needs_names = []
  ie_lines = {}
  sites.each do |s|
    vs = offset_of(lines, line_off, s.vl, s.vc)
    ve = offset_of(lines, line_off, s.vel, s.vec)
    if vs.nil? || ve.nil? || ve <= vs
      report << "#{path}:#{s.vl}:#{s.vc}: span outside the file (#{s.fn} #{s.kind})"
      counts['skipped'] += 1
      next
    end
    var = text[vs...ve]
    unless var =~ /(\A|\.)#{s.fn}\z/
      report << "#{path}:#{s.vl}:#{s.vc}: text #{var.inspect} is not #{s.fn} (#{s.kind})"
      counts['mismatch'] += 1
      next
    end
    case s.kind
    when 'ie-import', 'ie-hiding', 'ie-export'
      after = text[ve..]
      before = text[0...vs]
      if after =~ /\A\s*,[ \t]*/
        edits << [vs, ve + Regexp.last_match(0).length, '', "#{s.kind} #{s.fn}", nil]
      elsif before =~ /,[ \t]*\n?[ \t]*\z/
        edits << [vs - Regexp.last_match(0).length, ve, '', "#{s.kind} #{s.fn}", nil]
      else
        edits << [vs, ve, '', "#{s.kind} #{s.fn}", nil]
      end
      ie_lines[s.vl] = true
      counts[s.kind] += 1
    when 'app', 'app-fun', 'dollar'
      as_ = offset_of(lines, line_off, s.al, s.ac)
      ae = offset_of(lines, line_off, s.ael, s.aec)
      if as_.nil? || ae.nil? || ae <= as_ || as_ < ve
        report << "#{path}:#{s.vl}:#{s.vc}: argument span unusable (#{s.fn} #{s.kind})"
        counts['skipped'] += 1
        next
      end
      fn = s.fn
      kind = s.kind
      repl = lambda do |arg|
        arg_p = atomic?(arg) ? arg.strip : "(#{arg.strip})"
        r = case style
            when 'base' then "maybe (error \"#{fn}: empty list\") #{alias_name}.#{fn} (#{alias_name}.nonEmpty #{arg_p})"
            else "#{alias_name}.#{fn} (expectNonEmpty #{arg_p})"
            end
        kind == 'app-fun' ? "(#{r})" : r
      end
      edits << [vs, ae, repl, "#{s.kind} #{s.fn}", as_]
      needs_ne = true
      counts[s.kind] += 1
    when 'bare'
      repl = case style
             when 'base' then "maybe (error \"#{s.fn}: empty list\") #{alias_name}.#{s.fn} . #{alias_name}.nonEmpty"
             else "#{alias_name}.#{s.fn} . expectNonEmpty"
             end
      # already alone in parentheses: no second pair
      repl = "(#{repl})" unless text[vs - 1] == '(' && text[ve] == ')'
      edits << [vs, ve, repl, "bare #{s.fn}", nil]
      needs_ne = true
      needs_dot = true
      counts['bare'] += 1
    else
      report << "#{path}:#{s.vl}:#{s.vc}: #{s.kind} #{s.fn}: by hand"
      counts['by hand'] += 1
    end
  end
  next if edits.empty?
  if needs_ne
    if style == 'base'
      needs_names << 'maybe' unless in_scope?(imports, 'maybe', %w[Data.Maybe Prelude])
      needs_names << 'error' unless in_scope?(imports, 'error', %w[Prelude])
      needs_names << '(.)' if needs_dot && !in_scope?(imports, '(.)', %w[Data.Function Prelude])
    elsif sites[0].mod != 'GHC.Utils.Misc'
      needs_names << 'expectNonEmpty' unless in_scope?(imports, 'expectNonEmpty', %w[GHC.Utils.Misc], false)
    end
  end
  if dry
    edits.sort_by { |e| e[0] }.each do |st, en, repl, label, as_|
      r = repl.respond_to?(:call) ? repl.call(text[as_...en]) : repl
      puts "#{path}:#{text[0...st].count("\n") + 1}: [#{label}] #{text[st...en].inspect} => #{r.inspect}"
    end
    puts "#{path}: + import qualified Data.List.NonEmpty as #{alias_name}" if needs_ne && add_ne
    puts "#{path}: + #{needs_names.join(', ')}" unless needs_names.empty?
    next
  end
  # deletions of neighbouring items of one list overlap on the comma
  # between them: merge them
  merged = []
  edits.sort_by { |e| e[0] }.each do |e|
    last = merged.last
    if last && last[2] == '' && e[2] == '' && e[0] <= last[1]
      last[1] = [last[1], e[1]].max
    else
      merged << e.dup
    end
  end
  edits = merged
  # apply, innermost (latest start) first; applied holds (original start,
  # original end, delta in the current text) of every edit so far
  applied = []
  edits.sort_by { |e| -e[0] }.each do |st, en, repl, _label, as_|
    shift = applied.select { |s0, e0, _| s0 >= st && e0 <= en }.sum { |_, _, d| d }
    en_now = en + shift
    r = repl.respond_to?(:call) ? repl.call(text[as_...en_now]) : repl
    one_line = !text[st...en_now].include?("\n") && !r.include?("\n")
    old_end_col = en_now - (text.rindex("\n", en_now - 1) || -1) - 1
    text[st...en_now] = r
    new_end = st + r.length
    new_end_col = new_end - (text.rindex("\n", new_end - 1) || -1) - 1
    applied << [st, en, r.length - (en_now - st)]
    d = new_end_col - old_end_col
    next if d.zero? || !one_line
    line_end = text.index("\n", new_end) || text.length
    rest = text[new_end...line_end].sub(/--.*\z/, '')
    m = rest.match(/(?<![\w'])(of|do|let|where|mdo|rec)(?![\w'])\s+(?=\S)/)
    next unless m
    c0 = new_end_col + m.end(0) - d # the block's column before the edit, 0-based
    pos = text.index("\n", new_end)
    while pos && pos + 1 < text.length
      line_start = pos + 1
      line_end = text.index("\n", line_start) || text.length
      line = text[line_start...line_end]
      unless line.strip.empty?
        indent = line[/\A[ \t]*/].length
        break if indent < c0
        if d > 0
          text[line_start, 0] = ' ' * d
          applied << [line_start, line_start, d]
          line_end += d
        elsif line[0, -d] == ' ' * -d
          text[line_start, -d] = ''
          applied << [line_start, line_start, d]
          line_end += d
        end
      end
      pos = text.index("\n", line_end)
    end
  end
  # an item list or hiding clause left empty
  lines = text.lines
  ie_lines.keys.each do |ln|
    idx = ln - 1
    next unless idx < lines.size
    l = lines[idx]
    if l =~ /\bhiding\s*\(\s*\)/
      lines[idx] = l.sub(/\s*\bhiding\s*\(\s*\)/, '')
    elsif l =~ /\A(>\s*|\s*)import\s+(qualified\s+)?[A-Z][A-Za-z0-9_.]*(\s+qualified)?(\s+as\s+[A-Z][A-Za-z0-9_.]*)?\s*\(\s*\)\s*;?\s*(--.*)?$/
      lines[idx] = ''
    end
  end
  text = lines.join
  # the imports the replacements need
  if needs_ne && (add_ne || !needs_names.empty?)
    lines = text.lines
    imports = parse_imports(lines)
    # after the first import: the last one may sit in a CPP conditional
    anchor = imports.min_by(&:first)
    prefix = anchor ? anchor.prefix : (path.end_with?('.lhs') && lines.any? { |l| l.start_with?('>') } ? '> ' : '')
    suffix = anchor ? anchor.suffix : ''
    new_lines = []
    new_lines << "#{prefix}import qualified Data.List.NonEmpty as #{alias_name}#{suffix}\n" if add_ne
    unless needs_names.empty?
      done = []
      if style == 'base'
        # extend a listed import of the name's home when the module has one
        { 'Prelude' => ['maybe', 'error', '(.)'], 'Data.Maybe' => ['maybe'], 'Data.Function' => ['(.)'] }.each do |home, can|
          im = imports.find { |x| !x.qualified && !x.hiding && x.items && x.mod == home && x.first == x.last }
          next unless im
          want = (needs_names & can) - done
          next if want.empty?
          l = lines[im.first]
          if l =~ /\(\s*\)/
            l = l.sub(/\(\s*\)/, "(#{want.join(', ')})")
          else
            l = l.sub(/\)(\s*;?\s*(--.*)?)\n\z/) { ", #{want.join(', ')})#{Regexp.last_match(1)}\n" }
          end
          lines[im.first] = l
          done += want
        end
        rest = needs_names - done
        new_lines << "#{prefix}import Prelude (#{rest.join(', ')})#{suffix}\n" unless rest.empty?
      else
        im = imports.find { |x| !x.qualified && !x.hiding && x.items && x.mod == 'GHC.Utils.Misc' && x.first == x.last }
        if im
          l = lines[im.first]
          l = l.sub(/\(\s*\)/, '(expectNonEmpty)') if l =~ /\(\s*\)/
          l = l.sub(/\)(\s*(--.*)?)\n\z/) { ", expectNonEmpty)#{Regexp.last_match(1)}\n" } unless l.include?('(expectNonEmpty)')
          lines[im.first] = l
        else
          new_lines << "#{prefix}import GHC.Utils.Misc (expectNonEmpty)#{suffix}\n"
        end
      end
    end
    unless new_lines.empty?
      if imports.empty?
        at = lines.index { |l| l =~ /\bwhere\b/ && lines[0..lines.index(l)].any? { |x| x =~ /\A(>\s*|\s*)module\b/ } }
        if at.nil?
          report << "#{path}: no import to anchor #{new_lines.map(&:strip).join('; ')} on: by hand"
          counts['by hand'] += 1
        else
          lines.insert(at + 1, *new_lines)
        end
      else
        lines.insert(anchor.last + 1, *new_lines)
      end
    end
    text = lines.join
  end
  File.binwrite(full, text.encode(text.encoding))
  counts['files'] += 1
end
puts report
puts counts.sort.map { |k, v| "#{k} #{v}" }.join(', ')
