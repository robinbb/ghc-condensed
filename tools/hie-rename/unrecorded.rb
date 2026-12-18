#!/usr/bin/env ruby
# frozen_string_literal: true
#
# The occurrences HIE did not record: HIE files leave out some names (the
# operand of a backtick right section, `(`elem` xs)`, in a third of the
# compiler's), so rename.rb cannot rename them, and a missed use of a
# renamed binder then means the outer binding, silently when the types
# agree. For each file of a rename log (rename.rb's stdout), every token of
# a renamed name in the text HIE saw (git HEAD, or HEAD with --drop-ns's
# pragma edit) outside comments and strings at a position no HIE occurrence
# has is listed, with the line, for review; a line is skipped only inside a
# CPP branch none of whose lines HIE recorded (an inactive branch), since
# HIE can also leave out whole statements (the rest of a `do` block).
#
#   ruby tools/hie-rename/unrecorded.rb DUMP RENAMES... [--drop-ns]
require 'set'
drop = ARGV.delete('--drop-ns')
dump, *logs = ARGV
renamed = Hash.new { |h, k| h[k] = [] } # path => [[name, binder line]]
logs.each { |l| File.foreach(l) { |x| a = x.split("\t"); renamed[a[0]] << [a[3], a[1].to_i] if a[3] } }
have = Hash.new { |h, k| h[k] = Set.new }
live = Hash.new { |h, k| h[k] = Set.new } # lines HIE recorded anything on
File.foreach(dump) do |l|
  a = l.chomp.split("\t", -1)
  next unless renamed.key?(a[9])
  have[a[9]] << [a[4].to_i, a[5].to_i]
  live[a[9]] << a[4].to_i
end
renamed.each do |path, names|
  rel = path.sub("#{Dir.pwd}/", '')
  text = `git show HEAD:'#{rel}' 2>/dev/null`
  next if text.empty?
  if drop
    text = text.lines.map do |l|
      next l unless l =~ /\{-#\s*OPTIONS(?:_GHC)?\b/ && l =~ /-W(?:no-)?name-shadowing/
      l2 = l.gsub(/\s*-W(?:no-)?name-shadowing(?=\s|#)/, '')
      l2 =~ /\{-#\s*OPTIONS(?:_GHC)?\s*#-\}\s*\z/ ? nil : l2
    end.compact.join
  end
  text = text.force_encoding('UTF-8').scrub
  # blank out comments and strings, keeping columns
  masked = text.gsub(/\{-.*?-\}/m) { |c| c.gsub(/[^\n]/, ' ') }
               .gsub(/--(?![!#$%&*+.\/<=>?@\\^|~:]).*$/) { |c| ' ' * c.size }
               .gsub(/"(?:\\.|[^"\\\n])*"/) { |c| ' ' * c.size }
  lines = masked.lines
  orig = text.lines
  bare = rel.end_with?(".lhs") ? orig.map { |l| l.sub(/\A>/, " ") } : orig
  # a line of a CPP branch none of whose lines HIE recorded is inactive
  dead = Set.new
  branch = nil
  orig.each_with_index do |l, i|
    if l =~ /\A\s*#\s*(if|ifdef|ifndef|elif|else|endif)\b/
      dead.merge(branch) if branch && branch.none? { |k| live[path].include?(k) }
      branch = $1 == "endif" ? nil : []
    elsif branch
      branch << i + 1
    end
  end
  starts = (1..orig.size).select { |k| bare[k - 1] =~ /\A[^\s#]/ && bare[k - 1] !~ /\A(--|\{-|-\})/ }
  names.uniq.each do |n, bl|
    re = /(?<![\w'])#{Regexp.escape(n)}(?![\w'#])/
    last = (starts.find { |k| k > bl } || orig.size + 1) - 1
    lines.each_with_index do |ln, i|
      next unless i + 1 >= bl && i + 1 <= last && !dead.include?(i + 1)
      ln.to_enum(:scan, re).each do
        col = Regexp.last_match.begin(0) + 1
        next if have[path].include?([i + 1, col])
        puts "#{rel}:#{i + 1}:#{col}: #{n} | #{orig[i].strip[0, 110]}"
      end
    end
  end
end
