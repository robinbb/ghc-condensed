#!/usr/bin/env ruby
# frozen_string_literal: true
# Import repairs after a do-bind rewrite round (rewrite-db.rb,
# revisit-db.rb), from the compiler's sites, one per line,
# `path<TAB>line<TAB>col<TAB>code<TAB>detail` (the detail is the message
# text, whitespace collapsed):
#   GHC-76037  a name not in scope (`>>` after a statement went back to a
#              body statement, `>>=` after one became a bind, `mapM_` or
#              `void` the rewrite introduced): the name joins the import
#              GHC suggests ("Add ‘x’ to one of these import lists"),
#              preferring the one that lists its sibling (`>>=` for `>>`,
#              `mapM` for `mapM_`, `many` for `skipMany`);
#   GHC-38856  redundant import items: each named item leaves the import
#              on the reported line (a class method inside `C(..)` too);
#   GHC-66111  a redundant import: the declaration goes.
# Sites of a file are applied bottom up; a site the tool cannot place is
# listed for a hand edit.
#   fix-imports-db.rb SITES... [--dry]
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
dry = ARGV.delete('--dry')
sites = ARGV.flat_map { |f| File.readlines(f).map(&:chomp) }.reject(&:empty?).map do |l|
  path, ln, col, code, detail = l.split("\t", 5)
  path = File.join(ROOT, path) unless path.start_with?('/')
  [path, ln.to_i, col.to_i, code, detail.to_s]
end.uniq { |s| s[0..3] }

SIBLING = { '>>' => '>>=', '>>=' => '>>', 'mapM_' => 'mapM', 'forM_' => 'forM', 'sequence_' => 'sequence',
            'replicateM_' => 'replicateM', 'skipMany' => 'many', 'skipMany1' => 'many1', 'traverse_' => 'traverse',
            'for_' => 'for', 'zipWithM_' => 'zipWithM', 'foldM_' => 'foldM', 'void' => 'when' }.freeze

def item_text(name) = name =~ /\A[\w']/ ? name : "(#{name})"

def import_span(lines, k)
  j = k
  text = lines[k]
  while text.count('(') > text.count(')') && j + 1 < lines.size
    j += 1
    text += lines[j]
  end
  [k, j]
end

# add an item at the front of the import list that starts on line k
def add_item(lines, k, name)
  l = lines[k]
  m = l.match(/\A(\s*import\s+(?:"[^"]*"\s+)?(?:qualified\s+)?[A-Z][\w.]*\s*(?:qualified\s+)?(?:as\s+[A-Z][\w.]*\s*)?(?:hiding\s*)?)\(\s*/) or return false
  return false if l =~ /\bhiding\s*\(/
  if l =~ /\A\s*import[^(]*\(\s*\)/
    lines[k] = l.sub(/\(\s*\)/, "(#{item_text(name)})")
  else
    lines[k] = m[1] + '(' + item_text(name) + ', ' + l[m[0].size..]
  end
  true
end

# drop a name (plain, operator or a method inside `C(..)`) from the import
# that starts on line k
def drop_item(lines, k, name)
  k0, k1 = import_span(lines, k)
  esc = Regexp.escape(name =~ /\A[\w']/ ? name : "(#{name})")
  (k0..k1).each do |i|
    l = lines[i]
    # `, x` before another item or the close; `x, ` first in the list; a
    # list of `x` alone (`(x)` becomes `()`, and `C()` then `C`)
    if l =~ /,\s*#{esc}(?=\s*[,)])/
      lines[i] = l.sub(/,\s*#{esc}(?=\s*[,)])/, '')
      return true
    elsif l =~ /(?<=\(|,\s)\s*#{esc}\s*,\s*/
      lines[i] = l.sub(/(?<=\(|,\s)\s*#{esc}\s*,\s*/, '')
      return true
    elsif l =~ /\(\s*#{esc}\s*\)/
      lines[i] = l.sub(/\(\s*#{esc}\s*\)/, '()').sub(/(?<=[\w'])\(\s*\)/, '')
      return true
    end
  end
  false
end

hand = []
sites.group_by(&:first).sort.each do |path, ss|
  unless File.file?(path)
    hand << "#{path}: no such file"
    next
  end
  lines = File.binread(path).force_encoding('UTF-8').split(/(?<=\n)/)
  changed = false
  log = []
  # redundant imports first (bottom up), then the missing names
  ss.select { |s| s[3] != '76037' }.sort_by { |s| -s[1] }.each do |(_, ln, _, code, detail)|
    k = ln - 1
    unless lines[k] =~ /\A\s*import\b/
      hand << "#{path}:#{ln}: redundant-import site is not an import line: #{lines[k].to_s.chomp}"
      next
    end
    if code == '66111'
      k0, k1 = import_span(lines, k)
      log << "- #{lines[k0..k1].join.strip}"
      (k0..k1).each { |i| lines[i] = '' }
      changed = true
    else
      names = detail[/The import of ‘([^’]*)’/, 1].to_s.split(/,\s*(?![^()]*\))/).map(&:strip)
      names.each do |nm|
        inner = nm[/\A[A-Z][\w']*\((.*)\)\z/, 1]
        target = inner ? inner.sub(/\A\((.*)\)\z/, '\1') : nm.sub(/\A\((.*)\)\z/, '\1')
        if drop_item(lines, k, target)
          log << "- #{target} (line #{ln})"
          changed = true
        else
          hand << "#{path}:#{ln}: cannot drop #{nm}: #{lines[k].chomp}"
        end
      end
    end
  end
  ss.select { |s| s[3] == '76037' }.each do |(_, ln, _, _, detail)|
    name = detail[/Not in scope: ‘([^’]+)’/, 1] || detail[/not in scope: ([^\s:]+)/, 1]
    unless name
      hand << "#{path}:#{ln}: no name in: #{detail[0, 120]}"
      next
    end
    next if lines.any? { |l| l =~ /\A\s*import\b.*(?<![\w'.])#{Regexp.escape(item_text(name))}(?![\w'])/ && l !~ /\bhiding\b/ } && log.any? { |x| x.include?("+ #{name}") }
    cands = detail.scan(/‘([A-Z][\w.]*)’ \(at [^:]+:(\d+):/).map { |m, l| [m, l.to_i] }
    pick = cands.find { |_, l| lines[l - 1].to_s =~ /(?<![\w'.])#{Regexp.escape(item_text(SIBLING[name].to_s))}(?![\w'])/ } if SIBLING[name]
    pick ||= cands.first
    if pick.nil? && SIBLING[name]
      # no suggestion in the message: the import that lists the sibling
      sib = Regexp.escape(item_text(SIBLING[name]))
      k = lines.index { |l| l =~ /\A\s*import\s+(Control\.Monad|Prelude|Data\.Functor|Data\.Foldable|Control\.Monad\.Extra)\b.*(?<![\w'.])#{sib}(?![\w'])/ && l !~ /\bhiding\b/ }
      k ||= lines.rindex { |l| l =~ /\A\s*import\s+(Control\.Monad|Prelude)\s*\(/ }
      pick = [lines[k][/import\s+([A-Z][\w.]*)/, 1], k + 1] if k
    end
    unless pick
      hand << "#{path}:#{ln}: no import suggested for #{name}: #{detail[0, 160]}"
      next
    end
    k = pick[1] - 1
    if add_item(lines, k, name)
      log << "+ #{name} in #{pick[0]} (line #{pick[1]})"
      changed = true
    else
      hand << "#{path}:#{ln}: cannot add #{name} to line #{pick[1]}: #{lines[k].to_s.chomp}"
    end
  end
  next unless changed
  puts path.sub("#{ROOT}/", '')
  log.uniq.each { |l| puts "  #{l}" }
  File.binwrite(path, lines.join) unless dry
end
puts '--- hand edits'
hand.each { |h| puts "  #{h.sub("#{ROOT}/", '')}" }
