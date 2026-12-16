#!/usr/bin/env ruby
# frozen_string_literal: true
# The import side of the `_ <- e` rewrite (rewrite-db.rb): a module that
# lists the names its syntax uses needs `>>=` in scope once it has a bind
# statement, and its `>>` import becomes redundant when the rewritten
# statement was the last body statement. Takes the compiler's sites, one
# per line, `path<TAB>line<TAB>col<TAB>code<TAB>detail`: GHC-76037 for
# `>>=` (the detail quotes it) and GHC-38856 or GHC-66111 for the `>>`
# item or the whole import that held it. The redundant item is deleted
# from the import list on the reported line (the whole declaration for
# GHC-66111); then `(>>=)` is inserted before the `(>>)` item of the
# import that provides `>>`, or, when that item is gone, into the first
# listed import of Control.Monad or Prelude. A file without either is
# reported for a hand edit. Sites of a file are applied bottom up.
#   fix-db-imports.rb SITES... [--dry]
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
dry = ARGV.delete('--dry')
sites = ARGV.flat_map { |f| File.readlines(f).map(&:chomp) }.reject(&:empty?).map do |l|
  path, ln, col, code, detail = l.split("\t")
  path = File.join(ROOT, path) unless path.start_with?('/')
  [path, ln.to_i, col.to_i, code, detail.to_s]
end.uniq { |s| s[0..3] }

def drop_item(line, item)
  # `, (>>)`, `(>>), ` or a lone `((>>))`
  [/,\s*#{Regexp.escape(item)}(?=\s*[,)])/, /#{Regexp.escape(item)}\s*,\s*/, /\(\s*#{Regexp.escape(item)}\s*\)/].each do |re|
    return line.sub(re) { |m| m.start_with?('(') && m.end_with?(')') ? '()' : '' } if line =~ re
  end
  nil
end

hand = []
sites.group_by(&:first).sort.each do |path, ss|
  lines = File.binread(path).force_encoding('UTF-8').split(/(?<=\n)/)
  changed = false
  removed_lines = []
  # redundant imports first, bottom up
  ss.select { |s| s[3] != '76037' }.sort_by { |s| -s[1] }.each do |(_, ln, _, code, detail)|
    l = lines[ln - 1]
    unless l =~ /\A\s*import\b/
      hand << "#{path}:#{ln}: redundant-import site is not an import line: #{l.chomp}"
      next
    end
    if code == '66111'
      removed_lines << l.chomp
      lines[ln - 1] = ''
      changed = true
    else
      names = detail[/The import of ‘([^’]*)’/, 1].to_s.split(/,\s*/)
      unless names == ['>>'] || names == ['Monad(>>)'] || names == ['(>>)']
        hand << "#{path}:#{ln}: names #{names.inspect} not just >>: #{l.chomp}"
        next
      end
      new = drop_item(l, '(>>)')
      if new.nil?
        hand << "#{path}:#{ln}: no (>>) item found: #{l.chomp}"
        next
      end
      if new =~ /\bMonad\s*\(\s*\)/
        new = new.sub(/\bMonad\s*\(\s*\)/, 'Monad')
      end
      lines[ln - 1] = new
      changed = true
    end
  end
  if ss.any? { |s| s[3] == '76037' }
    if lines.any? { |l| l =~ /\A\s*import\b.*\(>>=\)/ }
      hand << "#{path}: already imports (>>=)"
    elsif (i = lines.index { |l| l =~ /\A\s*import\b.*\(>>\)/ })
      lines[i] = lines[i].sub('(>>)', '(>>=), (>>)')
      changed = true
    elsif (i = lines.index { |l| l =~ /\A\s*import\s+(Control\.Monad|Prelude)\s*\(/ })
      lines[i] = lines[i].sub(/\A(\s*import\s+(?:Control\.Monad|Prelude)\s*\()\s*/) { "#{Regexp.last_match(1)}(>>=), " }
      changed = true
    else
      hand << "#{path}: no import to take (>>=)"
    end
  end
  next unless changed
  puts path.sub("#{ROOT}/", '')
  removed_lines.each { |l| puts "  - #{l}" }
  File.binwrite(path, lines.join) unless dry
end
puts '--- hand edits'
hand.each { |h| puts "  #{h.sub("#{ROOT}/", '')}" }
