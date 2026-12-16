#!/usr/bin/env ruby
# frozen_string_literal: true
#
# Fill the methods an instance leaves out, from the sweep's task outputs
# (build-warnings/sweep.rb --flag missing-methods --code 06201 --code
# 08585): a method of the minimal complete definition that an instance
# omits becomes `meth = error "meth: not implemented"`, what the runtime
# thunk was; a class declared in the same file gets it as a default
# method (one edit for all its instances) unless it has a MINIMAL pragma,
# an imported class's instance gets the binding in its body (a `where`
# appended when it has none) and the method is added to the import item
# that names the class, since an instance may only bind a visible
# method. `error` is imported where it is not in scope (`import Prelude
# (error)`, this fork has no implicit Prelude) and `fromString` under
# OverloadedStrings. The flag's mentions leave the OPTIONS_GHC pragmas,
# in every source of the test roots. The expected outputs beside the
# file lose the warning blocks and have their later positions shifted by
# the inserted lines. An omitted associated type (08585) and anything odd
# (explicit braces over several lines, a qualified-only Prelude) are
# listed for a hand edit.
#
#   ruby tools/fill-mm.rb SWEEP_DIR... [--apply] [--skip F,...]
#
# Without --apply, prints the plan. Paths are repository-relative.
require 'optparse'
require 'set'

ROOT = '/home/anon/repos/robinbb/ghc-condensed'
apply = false
skip = []
OptionParser.new do |o|
  o.on('--apply') { apply = true }
  o.on('--skip LIST') { |l| skip += l.split(',') }
end.parse!(ARGV)
abort 'fill-mm.rb SWEEP_DIR... [--apply] [--skip F,...]' if ARGV.empty?

Site = Struct.new(:file, :line, :col, :code, :formula, :head, :assoc)

# ---- the sites, from the task outputs ----------------------------------
sites = {}
ARGV.each do |d|
  Dir.glob(File.join(d, 'o', '*', 'output.txt')).each do |out|
    lines = File.readlines(out, chomp: true, encoding: 'UTF-8', invalid: :replace, undef: :replace)
    cwd = lines.find { |l| l.start_with?('cwd: ') }&.sub('cwd: ', '')
    label = lines.find { |l| l.start_with?('label: ') }&.sub('label: ', '')&.sub(/\Amirror:/, '')
    next unless cwd
    i = 0
    while i < lines.size
      m = lines[i].match(/\A(\S+?):(\d+):(\d+)(?:-\d+)?: warning: \[GHC-(06201|08585)\]/)
      unless m
        i += 1
        next
      end
      file = File.expand_path(m[1], cwd)
      file = (File.realpath(file) rescue file)
      rel = file.sub("#{ROOT}/", '')
      # a module typechecked through the sweep's mirror (its pragma named
      # the flag) reports the mirror path: map it back beside the label
      rel = File.join(File.dirname(label), File.basename(rel)) if rel.include?('/mirror/') && label
      j = i + 1
      body = []
      while j < lines.size && lines[j] !~ /\A\S+?:\d+:\d+/ && !lines[j].strip.empty? && lines[j] !~ /\A\s*\d*\s*\|/
        body << lines[j]
        j += 1
      end
      text = body.join(' ').gsub(/\s+/, ' ')
      head = text[/• In the instance declaration for ‘(.*?)’ ?/, 1]
      if m[4] == '06201'
        formula = text[/• No explicit implementation for (.*?) • In the instance/, 1]
        key = [rel, m[2].to_i, m[3].to_i, m[4]]
        sites[key] ||= Site.new(rel, m[2].to_i, m[3].to_i, m[4], formula, head, nil)
      else
        assoc = text[/No explicit associated type or default declaration for ‘(.*?)’/, 1]
        key = [rel, m[2].to_i, m[3].to_i, m[4], assoc]
        sites[key] ||= Site.new(rel, m[2].to_i, m[3].to_i, m[4], nil, head, assoc)
      end
      i = j
    end
  end
end

# ---- the minimal definition's formula: the methods to define ------------
def required(formula)
  tokens = formula.scan(/‘[^’]*’|\(|\)|,|\beither\b|\bor\b|\band\b/)
  pos = 0
  parse_expr = nil
  parse_atom = lambda do
    t = tokens[pos]
    if t == '('
      pos += 1
      r = parse_expr.call
      raise "expected ) in #{formula}" unless tokens[pos] == ')'
      pos += 1
      r
    elsif t =~ /\A‘(.*)’\z/
      pos += 1
      [Regexp.last_match(1)]
    else
      raise "unexpected #{t.inspect} in #{formula}"
    end
  end
  parse_expr = lambda do
    if tokens[pos] == 'either'
      pos += 1
      alts = [parse_atom.call]
      while tokens[pos] == 'or'
        pos += 1
        alts << parse_atom.call
      end
      alts.first
    else
      items = [parse_atom.call]
      while tokens[pos] == ',' || tokens[pos] == 'and'
        pos += 1
        pos += 1 if tokens[pos] == 'and'
        items << parse_atom.call
      end
      items.flatten
    end
  end
  r = parse_expr.call
  raise "trailing tokens in #{formula}" if pos != tokens.size
  r
end

def unqual(n) = n.sub(/\A(?:[A-Z][\w']*\.)+(?=.)/, '')
def binder(n) = n =~ /\A[a-z_][\w']*\z/ ? n : "(#{n})"

# ---- source structure ------------------------------------------------
# a line's code: a bird-track literate line without its `>`, a comment
# line of such a file as blank
def plain(line, lhs)
  return line unless lhs
  line.start_with?('>') ? line[1..].sub(/\A /, '') : (line.strip.empty? ? line : "\n")
end

def indent_of(s) = s[/\A[ \t]*/]

# the import statements: [[start_idx, end_idx, indent]]
def import_statements(lines, lhs)
  res = []
  i = 0
  while i < lines.size
    t = plain(lines[i], lhs)
    if t =~ /\A([ \t]*)import\b/
      ind = Regexp.last_match(1)
      j = i + 1
      j += 1 while j < lines.size && plain(lines[j], lhs) =~ /\A[ \t]+\S/ && indent_of(plain(lines[j], lhs)).size > ind.size
      res << [i, j - 1, ind]
      i = j
    else
      i += 1
    end
  end
  res
end

def statement_text(lines, lhs, s, e)
  (s..e).map { |i| plain(lines[i], lhs) }.join(' ').gsub(/\s+/, ' ').strip
end

# the class declaration of `cls`: [header_idx, where_idx, last_body_idx, body_indent, minimal?, brace_line?]
def find_class(lines, lhs, cls)
  lines.each_with_index do |l, i|
    t = plain(l, lhs)
    next unless t =~ /\A([ \t]*)class\b/
    cind = Regexp.last_match(1)
    hdr = t.dup
    k = i
    until hdr =~ /\bwhere\b/ || k + 1 >= lines.size || indent_of(plain(lines[k + 1], lhs)).size <= cind.size
      k += 1
      hdr << ' ' << plain(lines[k], lhs)
    end
    next unless hdr =~ /\bwhere\b/
    h = hdr.sub(/\{-#.*?#-\}/, '')
    h = h.split('=>').last
    h = h[/\A\s*(?:class\s+)?(.*?)\bwhere\b/m, 1] || ''
    name = h.strip.split.first
    next unless name == cls
    kl = plain(lines[k], lhs)
    brace = kl =~ /\bwhere\s*\{/ ? true : false
    b = k + 1
    last = k
    body_indent = nil
    if !brace && (m = kl.match(/\bwhere\b[ \t]*(?=\S)/)) && kl[m.end(0)..] !~ /\A--/
      body_indent = ' ' * m.end(0)
    end
    minimal = kl =~ /\{-#\s*MINIMAL/ ? true : false
    while b < lines.size
      bl = plain(lines[b], lhs)
      if bl.strip.empty?
        b += 1
        next
      end
      break if indent_of(bl).size <= cind.size
      body_indent ||= indent_of(bl)
      minimal = true if bl =~ /\{-#\s*MINIMAL/
      last = b
      b += 1
    end
    return [i, k, last, body_indent, minimal, brace]
  end
  nil
end

def names_in_scope?(lines, lhs, name, extra_modules)
  import_statements(lines, lhs).any? do |s, e, _|
    st = statement_text(lines, lhs, s, e)
    next false if st =~ /\Aimport qualified/
    if st =~ /\Aimport (?:safe )?Prelude\b(.*)\z/
      rest = Regexp.last_match(1).strip.sub(/\s*--.*\z/, '')
      if rest.empty? then true
      elsif rest =~ /\Ahiding\s*\((.*)\)/ then Regexp.last_match(1) !~ /(?<![\w'])#{Regexp.escape(name)}(?![\w'])/
      elsif rest =~ /\A\((.*)\)/ then Regexp.last_match(1) =~ /(?<![\w'])#{Regexp.escape(name)}(?![\w'])/ ? true : false
      else false
      end
    elsif st =~ /\Aimport (?:safe )?(?:#{extra_modules.map { |m| Regexp.escape(m) }.join('|')})\b(.*)\z/
      rest = Regexp.last_match(1).strip.sub(/\s*--.*\z/, '')
      rest.empty? || (rest =~ /\A\((.*)\)/ && Regexp.last_match(1) =~ /(?<![\w'])#{Regexp.escape(name)}(?![\w'])/) ? true : false
    else
      false
    end
  end
end

def error_in_scope?(lines, lhs) = names_in_scope?(lines, lhs, 'error', %w[GHC.Err GHC.Internal.Err GHC.Base GHC.Internal.Base GHC.Exception])
def from_string_in_scope?(lines, lhs) = names_in_scope?(lines, lhs, 'fromString', %w[Data.String GHC.Exts])

# where a new import goes: [after_idx, blank_after?, indent]
def import_point(lines, lhs)
  stmts = import_statements(lines, lhs)
  prelude = stmts.select { |s, _, _| plain(lines[s], lhs) =~ /\A[ \t]*import (?:safe )?Prelude\b/ }
  return [prelude.last[1], false, prelude.last[2]] unless prelude.empty?
  return [stmts.first[0] - 1, false, stmts.first[2]] unless stmts.empty?
  lines.each_with_index do |l, i|
    t = plain(l, lhs)
    next unless t =~ /\A[ \t]*module\b/
    k = i
    k += 1 until plain(lines[k], lhs) =~ /\bwhere\b/ || k + 1 >= lines.size
    return [k, true, '']
  end
  k = -1
  lines.each_with_index { |l, i| k = i if plain(l, lhs) =~ /\A\{-#/ }
  [k, true, '']
end

# the import item that names the class, with the methods added: an edit
# [idx, :replace, line] or nil (nothing lists the class, or it has (..))
# the names every import list brings in, bare or inside an item, and
# whether the Prelude is imported whole
def listed_names(lines, lhs)
  names = Set.new
  whole_prelude = false
  import_statements(lines, lhs).each do |s, e, _|
    st = statement_text(lines, lhs, s, e)
    whole_prelude = true if st =~ /\Aimport (?:safe )?Prelude\s*(?:--.*)?\z/
    next if st =~ /\bhiding\b/
    list = st[/\((.*)\)/m, 1]
    next unless list
    list.scan(/\([^()]*\)|[a-z_][\w']*/).each { |n| names << n.gsub(/\s+/, '') }
  end
  [names, whole_prelude]
end

# a method bound in an instance must be visible, through any import
def visible_edit(lines, lhs, cls, meths)
  listed, whole_prelude = listed_names(lines, lhs)
  import_statements(lines, lhs).each do |s, e, _|
    st = statement_text(lines, lhs, s, e)
    next if st =~ /\bhiding\b/
    prelude = st =~ /\Aimport (?:qualified )?(?:safe )?Prelude\b/ ? true : false
    item = /(?<![\w'.])#{Regexp.escape(cls)}(?![\w'])[ \t]*(\(((?:[^()]|\([^()]*\))*)\))?/
    (s..e).each do |i|
      t = plain(lines[i], lhs)
      from = i == s ? (t.index('(') || t.size) : 0
      seg = t[from..]
      m = seg.match(item)
      next unless m
      return nil if m[2] && m[2] =~ /(?<![\w])\.\.(?![\w])/
      return [:hand, "the #{cls} item spans several lines"] if m[1].nil? && seg[m.end(0)..] =~ /\A[ \t]*\(/
      return nil if prelude && whole_prelude
      present = m[2] ? m[2].split(',').map(&:strip).reject(&:empty?) : []
      missing = meths.map { |x| binder(x) }.reject { |b| present.include?(b) || listed.include?(b) }
      return nil if missing.empty?
      new_seg = seg.sub(m[0], "#{cls}(#{(present + missing).join(', ')})")
      new_t = t[0...from] + new_seg
      raw = lhs ? "> #{new_t}" : new_t
      return [i, :replace, raw]
    end
  end
  nil
end

FLAG_TOKEN = /(?<=\s)-(?:W(?:no-|error=|warn=|no-error=)?|f(?:no-)?warn-)missing-methods(?=\s|#)/

# ---- per file --------------------------------------------------------
hand = []
report = []
stderr_edits = []
by_file = sites.values.group_by(&:file)
Dir.glob(File.join(ROOT, '{testsuite,nofib,libraries/*/tests}', '**', '*.{hs,lhs,hsc,bkp}')).each do |f|
  rel = f.sub("#{ROOT}/", '')
  next if by_file.key?(rel)
  t = File.binread(f).force_encoding('UTF-8')
  next unless t.valid_encoding?
  by_file[rel] = [] if t =~ FLAG_TOKEN
end
by_file.sort.each do |file, fsites|
  if skip.include?(file) || skip.include?(File.basename(file))
    report << "#{file}: skipped (#{fsites.size} site(s))"
    next
  end
  path = File.join(ROOT, file)
  unless File.exist?(path)
    hand << "#{file}: missing"
    next
  end
  lines = File.binread(path).force_encoding('UTF-8').lines
  lhs = file.end_with?('.lhs') && lines.any? { |l| l.start_with?('>') }
  prefix = lhs ? '> ' : ''
  tab = lines.any? { |l| plain(l, lhs) =~ /\A\t/ }
  unit = tab ? "\t" : '  '
  edits = []   # [after_idx, [raw lines]] insertions; [idx, :where]; [idx, :delete]; [idx, :replace, raw]
  class_meths = Hash.new { |h, k| h[k] = [] }
  class_order = []
  inst_meths = Hash.new { |h, k| h[k] = [] }
  inst_cls = {}
  inst_order = []
  fsites.sort_by { |s| [s.line, s.col] }.each do |s|
    if s.code == '08585'
      hand << "#{file}:#{s.line}: associated type ‘#{s.assoc}’ of ‘#{s.head}’"
      next
    end
    meths = required(s.formula).map { |n| unqual(n) }.uniq
    cls = unqual(s.head.to_s.split.first.to_s)
    idx = s.line - 1
    unless plain(lines[idx], lhs) =~ /\binstance\b/
      hand << "#{file}:#{s.line}: no `instance` on the line (#{s.head})"
      next
    end
    cdecl = find_class(lines, lhs, cls)
    if cdecl && !cdecl[4]
      class_order << cls unless class_meths.key?(cls)
      class_meths[cls] |= meths
    else
      inst_order << idx unless inst_meths.key?(idx)
      inst_meths[idx] |= meths
      inst_cls[idx] = cls
    end
  end
  # class defaults
  class_order.each do |cls|
    _i, where_idx, last, body_indent, _m, brace = find_class(lines, lhs, cls)
    if brace
      wl = plain(lines[where_idx], lhs)
      if wl =~ /\}\s*\z/ && last == where_idx
        new_wl = wl.sub(/\}\s*\z/) { "; #{class_meths[cls].map { |m| "#{binder(m)} = error \"#{m}: not implemented\"" }.join('; ')} }\n" }
        edits << [where_idx, :replace, (lhs ? "> #{new_wl}" : new_wl)]
        report << "#{file}: class #{cls} (braces, one line): default #{class_meths[cls].join(', ')}"
      else
        hand << "#{file}: class #{cls} has explicit braces over several lines (#{class_meths[cls].join(', ')})"
      end
      next
    end
    body_indent ||= unit
    new_lines = class_meths[cls].map { |m| "#{prefix}#{body_indent}#{binder(m)} = error \"#{m}: not implemented\"\n" }
    edits << [last, new_lines]
    report << "#{file}: class #{cls}: default #{class_meths[cls].join(', ')} (after line #{last + 1})"
  end
  # instance bodies
  inst_order.each do |idx|
    meths = inst_meths[idx]
    t = plain(lines[idx], lhs)
    inst_indent = indent_of(t)
    k = idx
    until plain(lines[k], lhs) =~ /\bwhere\b/
      nxt = k + 1
      break if nxt >= lines.size
      nl = plain(lines[nxt], lhs)
      break if nl.strip.empty? || indent_of(nl).size <= inst_indent.size
      k = nxt
    end
    kl = plain(lines[k], lhs)
    if kl =~ /\bwhere\s*\{/
      hand << "#{file}:#{idx + 1}: explicit braces (#{meths.join(', ')})"
      next
    end
    if kl =~ /\bwhere\b/
      b = k + 1
      last = k
      body_indent = nil
      if (m = kl.match(/\bwhere\b[ \t]*(?=\S)/)) && kl[m.end(0)..] !~ /\A--/
        body_indent = ' ' * m.end(0)
      end
      while b < lines.size
        bl = plain(lines[b], lhs)
        if bl.strip.empty?
          b += 1
          next
        end
        break if indent_of(bl).size <= inst_indent.size
        body_indent ||= indent_of(bl)
        last = b
        b += 1
      end
      body_indent ||= inst_indent + unit
      new_lines = meths.map { |m| "#{prefix}#{body_indent}#{binder(m)} = error \"#{m}: not implemented\"\n" }
      edits << [last, new_lines]
      report << "#{file}:#{idx + 1}: instance body gains #{meths.join(', ')} (after line #{last + 1})"
    else
      body_indent = inst_indent + unit
      new_lines = meths.map { |m| "#{prefix}#{body_indent}#{binder(m)} = error \"#{m}: not implemented\"\n" }
      edits << [k, :where]
      edits << [k, new_lines]
      report << "#{file}:#{idx + 1}: instance gains `where` and #{meths.join(', ')} (line #{k + 1})"
    end
    # the methods must be visible: add them to the import item naming the class
    ve = visible_edit(lines, lhs, inst_cls[idx], meths)
    if ve && ve[0] == :hand
      hand << "#{file}:#{idx + 1}: #{ve[1]} (#{meths.join(', ')})"
      ve = nil
    end
    if ve
      unless edits.any? { |e| e[0] == ve[0] && e[1] == :replace }
        edits << ve
        report << "#{file}:#{ve[0] + 1}: import item #{inst_cls[idx]} gains #{meths.join(', ')}"
      else
        # two instances of one class: merge into the earlier replacement
        prev = edits.find { |e| e[0] == ve[0] && e[1] == :replace }
        merged_lines = lines.dup
        merged_lines[ve[0]] = prev[2]
        if (ve2 = visible_edit(merged_lines, lhs, inst_cls[idx], meths)) && ve2[0] != :hand
          prev[2] = ve2[2]
          report << "#{file}:#{ve[0] + 1}: import item #{inst_cls[idx]} gains #{meths.join(', ')}"
        end
      end
    end
  end
  next if edits.empty? && lines.none? { |l| l =~ FLAG_TOKEN }
  # imports
  needs_error = !class_order.empty? || !inst_order.empty?
  if needs_error && !error_in_scope?(lines, lhs)
    if import_statements(lines, lhs).any? { |s, e, _| statement_text(lines, lhs, s, e) =~ /\Aimport qualified Prelude/ } &&
       import_statements(lines, lhs).none? { |s, e, _| statement_text(lines, lhs, s, e) =~ /\Aimport (?:safe )?Prelude\b/ }
      hand << "#{file}: Prelude imported qualified only; `error` needs a qualified name"
    else
      at, blank, ind = import_point(lines, lhs)
      imp = ["#{prefix}#{ind}import Prelude (error)\n"]
      imp = ["\n"] + imp if blank
      imp << "\n" if blank && at + 1 < lines.size && lines[at + 1].strip != ''
      edits << [at, imp]
      report << "#{file}: import Prelude (error) after line #{at + 1}"
    end
  end
  if lines.any? { |l| l =~ /OverloadedStrings/ } && needs_error && !from_string_in_scope?(lines, lhs)
    at, blank, ind = import_point(lines, lhs)
    edits << [at, (blank ? ["\n"] : []) + ["#{prefix}#{ind}import Data.String (fromString)\n"]]
    report << "#{file}: import Data.String (fromString)"
  end
  # pragmas
  lines.each_with_index do |l, i|
    next unless l =~ FLAG_TOKEN
    nl = l.gsub(FLAG_TOKEN, '')
    nl = nl.gsub(/OPTIONS_GHC\s+/, 'OPTIONS_GHC ').gsub(/\s+#-\}/, ' #-}')
    if nl =~ /\{-#\s*OPTIONS_GHC\s*#-\}/
      edits << [i, :delete]
      report << "#{file}:#{i + 1}: pragma deleted"
    else
      edits << [i, :replace, nl]
      report << "#{file}:#{i + 1}: pragma loses the flag"
    end
  end
  # apply bottom-up; a deletion or replacement at i, a `where` append at i, insertions after i
  shifts = []  # [orig_line(1-based), delta]: positions > orig_line move by delta
  new_lines = lines.dup
  edits.sort_by { |e| [-e[0], e[1] == :delete ? 0 : (e[1] == :replace ? 1 : (e[1] == :where ? 2 : 3))] }.each do |i, what, raw|
    case what
    when :delete
      new_lines.delete_at(i)
      shifts << [i + 1, -1]
    when :replace
      new_lines[i] = raw.end_with?("\n") ? raw : raw + "\n"
    when :where
      body = new_lines[i].chomp
      if (c = body.index(/\s*--(?![!#$%&*+.\/<=>?@\\^|~:])/))
        body = body[0...c] + ' where' + body[c..]
      else
        body += ' where'
      end
      new_lines[i] = body + "\n"
    else
      new_lines.insert(i + 1, *what)
      shifts << [i + 1, what.size]
    end
  end
  # the expected outputs beside the file
  base = File.basename(file)
  dir = File.dirname(path)
  Dir.glob(File.join(dir, '*.{stderr,stdout}*')).sort.each do |exp|
    txt = File.binread(exp).force_encoding('UTF-8')
    next unless txt.valid_encoding?
    orig = txt.dup
    out = []
    xs = txt.lines
    i = 0
    dropped = 0
    while i < xs.size
      if xs[i] =~ /\A#{Regexp.escape(base)}:\d+:\d+(?:-\d+)?: warning: \[GHC-(?:06201|08585)\]/
        i += 1 until i >= xs.size || xs[i].strip.empty?
        i += 1
        dropped += 1
      else
        out << xs[i]
        i += 1
      end
    end
    txt = out.join
    unless shifts.empty?
      shift = ->(l) { l + shifts.sum { |p, d| l > p ? d : 0 } }
      txt = txt.gsub(/#{Regexp.escape(base)}:(\d+):/) { "#{base}:#{shift.call(Regexp.last_match(1).to_i)}:" }
      txt = txt.gsub(/#{Regexp.escape(base)}:\((\d+),(\d+)\)-\((\d+),(\d+)\)/) do
        "#{base}:(#{shift.call(Regexp.last_match(1).to_i)},#{Regexp.last_match(2)})-(#{shift.call(Regexp.last_match(3).to_i)},#{Regexp.last_match(4)})"
      end
    end
    next if txt == orig
    txt = txt.sub(/\A\n+/, '') if dropped.positive?
    stderr_edits << [exp.sub("#{ROOT}/", ''), txt, dropped]
  end
  File.write(path, new_lines.join) if apply
end

if apply
  stderr_edits.each do |exp, txt, _|
    if txt.strip.empty?
      File.delete(File.join(ROOT, exp))
    else
      File.write(File.join(ROOT, exp), txt)
    end
  end
end

puts report
puts
puts "expected outputs: #{stderr_edits.size}"
stderr_edits.each { |exp, txt, d| puts "  #{exp}: #{d} block(s) dropped#{txt.strip.empty? ? ', now empty: deleted' : ''}" }
puts
puts "hand (#{hand.size}):"
puts hand.map { |h| "  #{h}" }
puts
puts "sites #{sites.size} in #{by_file.size} files; #{apply ? 'applied' : 'dry run'}"
