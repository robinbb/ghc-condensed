#!/usr/bin/env ruby
# frozen_string_literal: true
# Each replacement the text fixer wrote, checked against a nesting-aware
# mask: one in a comment, a string or a binding position is reverted to
# the bare name, and an NE import nothing uses afterwards is dropped.
# Its site lists and logs live in the scratch directory
S = File.expand_path('../../_build-work/xp-text-fix', __dir__)
APPLY = ARGV.include?('--apply')
REPL = /\(maybe \(error "(head|tail|init|last): empty list"\) ([A-Z][\w.]*)\.\1 \. \2\.nonEmpty\)/
def states(code)
  st = Array.new(code.length, :code)
  i = 0
  n = code.length
  depth = 0
  while i < n
    c = code[i]
    c2 = code[i, 2]
    if depth > 0
      if c2 == '{-' then depth += 1; st[i] = st[i + 1] = :comment; i += 2
      elsif c2 == '-}' then depth -= 1; st[i] = st[i + 1] = :comment; i += 2
      else st[i] = :comment; i += 1
      end
    elsif c2 == '{-'
      depth = 1; st[i] = st[i + 1] = :comment; i += 2
    elsif c2 == '--' && code[i..].match?(/\A-+(?![!#$%&*+.\/<=>?@\\^|~:])/)
      j = code.index("\n", i) || n
      (i...j).each { |k| st[k] = :comment }
      i = j
    elsif c == '"'
      j = i + 1
      while j < n && code[j] != '"' && code[j] != "\n"
        j += 1 if code[j] == '\\'
        j += 1
      end
      (i..j).each { |k| st[k] = :string if k < n }
      i = j + 1
    elsif c == "'" && (i == 0 || code[i - 1] !~ /[\w']/) && (m = code[i..].match(/\A'(?:[^'\\\n]|\\[^\n'][^'\n]*?)'/))
      (i...(i + m[0].length)).each { |k| st[k] = :string }
      i += m[0].length
    else
      i += 1
    end
  end
  st
end
touched = File.readlines("#{S}/fix-xp-touched.txt", chomp: true).map { |r| "external-packages/#{r}" }
flagged = Hash.new { |h, k| h[k] = [] }
touched.each do |f|
  raw = File.binread(f)
  bird = f.end_with?('.lhs') && raw.lines.any? { |l| l.start_with?('>') }
  code = bird ? raw.lines.map { |l| l.start_with?('>') ? ' ' + l[1..] : l.gsub(/[^\n]/, ' ') }.join : raw
  st = states(code)
  raw.to_enum(:scan, REPL).each do
    md = Regexp.last_match
    pos = md.begin(0)
    ls = (raw.rindex("\n", pos) || -1) + 1
    le = raw.index("\n", pos) || raw.length
    prefix = raw[ls...pos]
    suffix = raw[md.end(0)...le]
    why = if st[pos] != :code then st[pos].to_s
          elsif prefix =~ /\\\s*\z/ then 'lambda'
          elsif prefix =~ /\(\s*\z/ && suffix =~ /\A\s*(?:[A-Z][\w.]*\.)?(:|`)/ then 'infix pattern'
          elsif prefix =~ /:\s*\z/ && suffix =~ /\A\s*(\)|:|<-|=[^=]|->)/ then 'cons pattern'
          elsif prefix =~ /[(:]\s*\z/ && suffix =~ /\A\s*\)\s*->/ then 'alternative pattern'
          elsif prefix =~ /\A\s*(let|where)?\s*\(/ && suffix =~ /\)\s*(=[^=]|<-)/ && prefix !~ /=[^=]|<-|->/ then 'pattern binding'
          elsif prefix =~ /\b(let|where)\s*\z/ && suffix =~ /\A\s*=[^=]/ then 'local binding'
          elsif suffix =~ /\A\s*=[^=]/ && prefix !~ /=[^=]|<-|->|\$|\.\s*\z/ then 'binder before ='
          elsif prefix =~ /\A\s*>?\s*\z/ && suffix =~ /\A\s*(::|[\w\s]*=[^=])/ then 'definition'
          end
    flagged[f] << [pos, md[0], md[1], why, raw[ls...le].strip[0, 110]] if why
  end
end
total = flagged.values.sum(&:size)
puts "flagged #{total} in #{flagged.size} files"
flagged.each { |f, xs| xs.each { |(_, _, n, why, line)| puts "#{why}\t#{f.sub('external-packages/', '')}: #{n}: #{line}" } }
exit unless APPLY
flagged.each do |f, xs|
  raw = File.binread(f)
  xs.sort_by { |x| -x[0] }.each { |(pos, text, n, _, _)| raw[pos...(pos + text.length)] = n }
  unless raw.match?(/\bNE\.\w/)
    head = `git show HEAD:#{f} 2>/dev/null`
    imp = "import qualified Data.List.NonEmpty as NE\n"
    raw.sub!(imp, '') if raw.include?(imp) && !head.include?(imp)
    raw.sub!("> #{imp}", '') if raw.include?("> #{imp}") && !head.include?("> #{imp}")
  end
  File.binwrite(f, raw)
end
puts 'applied'
