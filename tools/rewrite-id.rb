#!/usr/bin/env ruby
# frozen_string_literal: true
# Identity conversions (2026-12-14, -Widentities deleted: a call of
# fromIntegral, realToFrac, toInteger or toRational at a type T -> T is an
# error). From a site list (path:line:col<TAB>conv, the compiler's
# positions; the token is searched on its line when the column has moved,
# as in a .hsc file), each site is rewritten by its shape: `f x`, `f (e)`,
# `f $ e`, `f <$> e`, `f >$< p`, `f >>> g`, `f . g` and `f `fmap` e` lose
# `f` and the operator; `g . f` loses `. f`; a bare `f` (a definition `n =
# f`, an argument, `f :: T -> T`) becomes `id`. Then an import item naming a
# conversion the file no longer uses goes. Sites the shapes do not cover
# are listed for a hand edit (a CPP macro's body among them).
#   rewrite-id.rb SITES [--dry]
dry = ARGV.delete('--dry')
sites_file = ARGV[0] or abort 'rewrite-id.rb SITES [--dry]'
Dir.chdir('/home/anon/repos/robinbb/ghc-condensed')
NAMES = %w[fromIntegral realToFrac toInteger toRational].freeze
NAME_RE = /(?<![\w'.])((?:[A-Z]\w*\.)*(?:#{NAMES.join('|')}))(?![\w'])/
by_file = Hash.new { |h, k| h[k] = [] }
File.readlines(sites_file).each { |x| k, = x.chomp.split("\t"); p, l, c = k.split(':'); by_file[p] << [l.to_i, c.to_i] }
shapes = Hash.new(0); hand = []; samples = Hash.new { |h, k| h[k] = [] }
# the atom after position i of a line: an identifier, a literal, or a
# balanced bracketed group; nil when none
def atom_end(line, i)
  i += 1 while i < line.size && line[i] == ' '
  return nil if i >= line.size
  case line[i]
  when '(', '[' then depth = 0; j = i
    while j < line.size
      depth += 1 if '(['.include?(line[j]); depth -= 1 if ')]'.include?(line[j])
      return j + 1 if depth.zero?
      j += 1
    end
    nil
  when /[A-Za-z_]/ then line[i..][/\A[A-Za-z_][\w'.]*#*/].size + i
  when /[0-9]/ then line[i..][/\A[0-9][\w.]*#*/].size + i
  when '-' then (line[i + 1] =~ /[0-9]/) ? line[i..][/\A-[0-9][\w.]*/].size + i : nil
  else nil
  end
end
by_file.each do |path, sites|
  lines = File.readlines(path) rescue (sites.each { |l, c| hand << "#{path}:#{l}:#{c}: unreadable" }; next)
  imports_needed_id = false
  removed = Hash.new(0)
  sites.sort.reverse.each do |l, c|
    line = lines[l - 1] or (hand << "#{path}:#{l}:#{c}: no such line"; next)
    tok = line[(c - 1)..].to_s[/\A(?:[A-Z]\w*\.)*(?:#{NAMES.join('|')})(?![\w'])/]
    unless tok
      m = line.match(NAME_RE) or (hand << "#{path}:#{l}:#{c}: #{line.strip[0, 80]}"; next)
      c = m.begin(0) + 1; tok = m[0]
    end
    s = c - 1; e = s + tok.size
    before = line[0, s]; after = line[e..]
    shape = nil; new = nil
    if (mm = before.match(/(?<![\w'.])(fmap|map|liftM|liftA)\s+\z/))
      # `map f . g`, `fmap f $ e`, `map f xs`: the mapping goes with the
      # conversion, and so does an operator that follows them
      op = after.match(/\A\s*(\$|<\$>|\.)\s+/)
      shape = "#{mm[1]} f#{op ? " #{op[1]}" : ''} e"; new = before[0, before.size - mm[0].size] + (op ? after[op[0].size..] : after.lstrip)
    elsif (m = before.match(/\s*\.\s*\z/)) && after =~ /\A\s*(\$|<\$>|>\$<|>>>)\s+/
      # `g . f $ e`, `g . f <$> e`: the conversion ends a composition; `. f` goes
      shape = 'g . f op e'; new = before[0, before.size - m[0].size] + after
    elsif (m = after.match(/\A\s*(\$|<\$>|>\$<|>>>|\.)\s+/))
      shape = "f #{m[1]} e"; new = before + after[m[0].size..]
    elsif (m = after.match(/\A\s*`fmap`\s+/))
      shape = 'f `fmap` e'; new = before + after[m[0].size..]
    elsif (m = before.match(/\s*\.\s*\z/)) && after =~ /\A\s*[)\],}]|\A\s*\z/
      shape = 'g . f'; new = before[0, before.size - m[0].size] + after
elsif before.rstrip =~ /[\w'.)\]]\z/ && before.rstrip !~ /(?<![\w'.])(then|else|do|of|in|let|where|if)\z/ && before.rstrip !~ /\.\z/
  # the conversion is an argument of something else: the identity
  shape = 'argument -> id'; new = before + 'id' + after; imports_needed_id = true
elsif (ae = atom_end(after, 0)) && after[0, ae] !~ /\A\s*(::|=|<-|->)/
shape = after.lstrip.start_with?('(', '[') ? 'f (e)' : 'f x'
rest = after.lstrip
atom = rest[0, atom_end(rest, 0)]
# `(f x)` around an atom, or `(f (e))`, keeps one pair of parentheses
if before =~ /\(\s*\z/ && rest[atom.size..] =~ /\A\s*\)/ && (shape == 'f (e)' || atom =~ /\A[\w'.]+#*\z/)
  before = before.sub(/\(\s*\z/, ''); rest = rest.sub(/\A#{Regexp.escape(atom)}\s*\)/) { atom }
  shape += ', parens dropped'
end
new = before + rest
    else
      shape = 'bare -> id'; new = before + 'id' + after; imports_needed_id = true
    end
    shapes[shape] += 1
    samples[shape] << "#{path}:#{l}: #{line.strip[0, 70]}  =>  #{new.strip[0, 70]}" if samples[shape].size < 2
    lines[l - 1] = new
    removed[tok.split('.').last] += 1
  end
  text = lines.join
  # an import item naming a conversion the file no longer uses
  code = text.gsub(/^import\b[^\n]*(?:\n[ \t][^\n]*)*/, '').gsub(/--[^\n]*/, '')
removed.each_key do |n|
  next if code =~ /(?<![\w'.])#{n}(?![\w'])/
  # the import lists, balanced: an item `n` goes with its comma, an item
  # `C(n)` goes whole, `C(.., n, ..)` loses n; a list left empty takes its
  # declaration with it
  text.to_enum(:scan, /^import\b[^\n]*(?:\n[ \t][^\n]*)*/).map { Regexp.last_match }.reverse_each do |md|
    decl = md[0]
    next if decl =~ /\bhiding\b/
    open = decl.index('(') or next
    depth = 0; close = nil; items = []; start = open + 1
    (open...decl.size).each do |i|
      ch = decl[i]
      depth += 1 if ch == '('
      depth -= 1 if ch == ')'
      if depth.zero? then close = i; items << [start, i]; break end
      if ch == ',' && depth == 1 then items << [start, i]; start = i + 1 end
    end
    next unless close
    texts = items.map { |x, y| decl[x...y].strip }
    victims = items.each_index.select { |k| t = texts[k]; t == n || t =~ /\A[A-Z]\w*\s*\(\s*#{n}\s*\)\z/ }
    inner = items.each_index.select { |k| texts[k] =~ /\A[A-Z]\w*\s*\(.*(?<![\w'])#{n}(?![\w']).*\)\z/ && !victims.include?(k) }
    next if victims.empty? && inner.empty?
    d = decl.dup
    inner.reverse_each { |k| x, y = items[k]; d[x...y] = d[x...y].sub(/,\s*#{n}(?![\w'])|(?<![\w'])#{n}\s*,\s*/, '') }
    if victims.size == items.size
      d = ''
    else
      victims.reverse_each do |k|
        x, y = items[k]
        if k == items.size - 1 then d[(items[k - 1][1])...y] = '' else d[x...(items[k + 1][0])] = '' end
      end
    end
    text[md.begin(0)...md.end(0)] = d.sub(/\A\n/, '')
  end
  text = text.gsub(/^\n(?=\n)/, '')
end
  if imports_needed_id && text =~ /^import Prelude \(([^)]*)\)/ && $1 !~ /\bid\b/
    text = text.sub(/^import Prelude \(([^)]*)\)/) { "import Prelude (#{$1.strip}, id)" }
  end
  File.write(path, text) unless dry
end
puts "#{shapes.values.sum} sites rewritten in #{by_file.size} files#{dry ? ' (dry)' : ''}"
shapes.sort_by { |_, n| -n }.each { |s, n| puts "#{n}\t#{s}"; samples[s].each { |x| puts "\t  #{x}" } }
puts "hand: #{hand.size}"; hand.each { |h| puts "  #{h}" }
