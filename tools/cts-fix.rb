# frozen_string_literal: true
# Mechanical fixes of cabal-testsuite fixture and script sites (2026-12-15),
# from a cts-sites.rb list (test, file, line, col, code, message):
#   66111/38856  unused imports: written as unused.rb trim sites (JSON) and
#                trimmed by it;
#   81995        a discarded value: a statement that is a whole replicateM,
#                mapM or forM takes the underscore form, any other `void $`
#                (the package's style; Test.Cabal.Prelude re-exports
#                Control.Monad);
#   40910        an unused binder: a let- or where-bound variable that is
#                the whole left-hand side is deleted with its continuation
#                lines (never a top-level one at column 1), any other binder (a bind, a lambda or function
#                argument, a tuple or case pattern) becomes _name.
# Anything else is listed for a hand edit.
#   ruby tools/cts-fix.rb SITES.tsv OUT.json [--apply]
require 'json'
ROOT = File.expand_path('../libraries/Cabal/cabal-testsuite', __dir__)
sites = File.readlines(ARGV[0]).map { |l| l.chomp.split("\t") }.uniq { |s| s[1..4] }
apply = ARGV.include?('--apply')
trim = []
edits = Hash.new { |h, k| h[k] = [] }
hand = []
sites.each do |_test, file, line, col, code, msg|
  path = File.join(ROOT, file)
  src = File.readlines(path)[line.to_i - 1].to_s
  case code
  when '66111'
    mod = src[/\Aimport\s+(?:qualified\s+)?([\w.]+)/, 1] or (hand << [file, line, code, src.strip]; next)
    trim << { 'dir' => ROOT, 'path' => file, 'line' => line.to_i, 'kind' => 'whole', 'mod' => mod, 'names' => [], 'source' => src.chomp }
  when '38856'
    mod = src[/\Aimport\s+(?:qualified\s+)?([\w.]+)/, 1]
    names = msg[/import of ‘(.*?)’/, 1].to_s.split(/,\s*/)
    trim << { 'dir' => ROOT, 'path' => file, 'line' => line.to_i, 'kind' => 'names', 'mod' => mod, 'names' => names, 'source' => src.chomp }
  when '81995'
    edits[path] << [line.to_i, col.to_i, :discard]
  when '40910'
    name = msg[/not used: ‘(.*?)’/, 1]
    if name.nil? || msg.include?('data constructor') then hand << [file, line, code, msg]; next end
    edits[path] << [line.to_i, col.to_i, :unused, name]
  else
    hand << [file, line, code, msg]
  end
end
File.write(ARGV[1], JSON.pretty_generate(trim))
edits.each do |path, es|
  lines = File.readlines(path)
  es.sort_by { |e| [-e[0], -e[1]] }.each do |ln, col, kind, name|
    i = ln - 1
    l = lines[i]
    c = col - 1
    if kind == :discard
      rest = l[c..]
      if (m = rest.match(/\A(replicateM|mapM|forM)\s/))
        lines[i] = l[0...c] + m[1] + '_' + rest[m[1].size..]
      else
        lines[i] = l[0...c] + 'void $ ' + rest
      end
    else
      l[c, name.size] == name or (hand << [path, ln, '40910', "#{name} not at column"]; next)
      before = l[0...c]
      after = l[(c + name.size)..]
      if c.positive? && before =~ /\A\s*(let\s+)?\z/ && after =~ /\A\s*=[^=>]/ && !before.include?('let ') ||
         before =~ /\A\s*let\s+\z/ && after =~ /\A\s*=[^=>]/
        # the whole left-hand side of a binding: delete it and its continuation
        ind = l[/\A\s*/].size + (before.include?('let ') ? 4 : 0)
        j = i + 1
        j += 1 while j < lines.size && lines[j] =~ /\A\s*\S/ && lines[j][/\A\s*/].size > ind
        if before.include?('let ')
          # `let x = e` alone in its let: drop the statement
          lines.slice!(i...j)
        else
          lines.slice!(i...j)
        end
      else
        lines[i] = before + '_' + name + after
      end
    end
  end
  File.write(path, lines.join) if apply
  puts "#{apply ? 'edited' : 'would edit'} #{path.delete_prefix(ROOT + '/')}"
end
puts "trim sites: #{trim.size}"
hand.each { |h| puts "HAND #{h.join(' | ')}" }
