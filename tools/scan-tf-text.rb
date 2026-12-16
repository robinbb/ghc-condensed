#!/usr/bin/env ruby
# frozen_string_literal: true
#
# A text scan for unused type patterns in sources no built compiler of the
# fork compiles with its own checker (the compiler package and ghc-bin are
# compiled by the bootstrap compiler, whose -Wunused-type-patterns misses a
# variable nested in a pattern, and only haddock's typecheck pass sees them,
# stopping at the first failing module). For every `type instance`, `data
# instance` or `newtype instance`, every equation of a closed family and
# every associated instance in an instance body, a type variable that occurs
# once in the patterns, not at all on the right-hand side and not in the
# enclosing class instance head, and does not begin with an underscore, is a
# candidate. A declaration with an explicit forall is skipped (listed). The
# output is rewrite-utp.rb's site list: path<TAB>line<TAB>col<TAB>name,
# the column that of the first pattern. Heuristic: the compiler confirms.
#
#   scan-tf-text.rb DIR... > sites.tsv

VAR = /(?<![\w'.])[a-z][\w']*/
def mask(src)
  s = src.gsub(/\{-.*?-\}/m) { |m| m.gsub(/\S/, ' ') }
  s = s.gsub(/"(?:[^"\\\n]|\\.)*"/) { |m| m.gsub(/\S/, ' ') }
  s.gsub(/--[^\n]*/) { |m| ' ' * m.size }
end

def lhs_split(text)
  depth = 0; i = 0
  while i < text.size
    ch = text[i]
    case ch
    when '(', '[' then depth += 1
    when ')', ']' then depth -= 1
    when '='
      return [text[0...i], text[(i + 1)..], :eq] if depth.zero? && text[i + 1] != '>' && text[i + 1] != '=' && text[i - 1] != '=' && text[i - 1] != '/' && text[i - 1] != '<' && text[i - 1] != '>'
    when ':'
      return [text[0...i], text[(i + 2)..], :sig] if depth.zero? && text[i + 1] == ':'
    when 'w'
      return [text[0...i], text[(i + 5)..], :where] if depth.zero? && text[i, 5] == 'where' && text[i + 5] !~ /[\w']/ && (i.zero? || text[i - 1] !~ /[\w']/)
    when 'd'
      return [text[0...i], '', :deriving] if depth.zero? && text[i, 8] == 'deriving' && text[i + 8] !~ /[\w']/ && (i.zero? || text[i - 1] !~ /[\w']/)
    end
    i += 1
  end
  [text, '', :none]
end

skipped = []
ARGV.each do |dir|
  Dir.glob("#{dir}/**/*.hs").sort.each do |path|
    src = File.read(path, encoding: 'UTF-8').scrub
    lines = mask(src).lines.map(&:chomp)
    raw = src.lines.map(&:chomp)
    inst_vars = nil; inst_indent = nil     # the enclosing class instance head's variables
    closed = nil                            # indentation of a closed family's header
    i = 0
    while i < lines.size
      l = lines[i]
      if l =~ /\A\s*#/ then i += 1; next end
      ind = l[/\A\s*/].size
      if l =~ /\Ainstance\b/
        head = l; j = i
        while head !~ /\bwhere\b/ && j + 1 < lines.size && lines[j + 1] =~ /\A\s+\S/
          j += 1; head += ' ' + lines[j]
        end
        inst_vars = head.sub(/\bwhere\b.*/m, '').scan(VAR).uniq - %w[instance forall]; inst_indent = 0
      elsif l =~ /\A\S/ && l !~ /\A\s*$/
        inst_vars = nil
      end
      if l =~ /\A\s*type\s+family\b.*\bwhere\s*\z/
        closed = ind; i += 1; next
      end
      closed = nil if closed && (l =~ /\A\s*\z/ ? false : ind <= closed)
      kind = nil; start = nil
      if (m = l.match(/\A(\s*(?:type|data|newtype)\s+instance\s+)/))
        kind = :instance; start = m[1].size
      elsif inst_vars && ind.positive? && (m = l.match(/\A(\s+(?:type|data|newtype)\s+)(?!instance\b|family\b)[A-Z]/))
        kind = :assoc; start = m[1].size
      elsif closed && ind > closed && (m = l.match(/\A(\s+)[A-Z][\w']*\s/))
        kind = :closed; start = m[1].size
      end
      unless kind then i += 1; next end
      # the declaration: continuation lines more indented than this one
      j = i; text = l[start..]
      while j + 1 < lines.size && lines[j + 1] !~ /\A\s*\z/ && lines[j + 1] !~ /\A\s*#/ && lines[j + 1][/\A\s*/].size > ind
        j += 1; text += "\n" + lines[j]
      end
      body = kind == :closed ? text : text.sub(/\A\s*[A-Z][\w'.]*\s*/, '')   # drop the family name
      body = text if kind == :closed
      if body =~ /\A\s*forall\b/
        skipped << "#{path}:#{i + 1}: explicit forall"; i = j + 1; next
      end
      fam = text[/\A\s*[A-Z][\w'.]*\s*/]
      unless fam
        skipped << "#{path}:#{i + 1}: no family name at the start (an operator family?)"; i = j + 1; next
      end
      lhs, rhs, = lhs_split(kind == :closed ? body.sub(/\A\s*[A-Z][\w'.]*\s*/, '') : body)
      col = start + 1 + fam.size
      vars = lhs.scan(VAR).reject { |v| v == 'forall' }
      vars.tally.each do |v, k|
        next unless k == 1
        next if v.start_with?('_')
        next if rhs =~ /(?<![\w'])#{Regexp.escape(v)}(?![\w'])/
        next if inst_vars && kind == :assoc && inst_vars.include?(v)
        puts [path, i + 1, col, v].join("\t")
      end
      i = j + 1
    end
  end
end
warn "#{skipped.size} declarations with an explicit forall skipped"; skipped.each { |s| warn s }
