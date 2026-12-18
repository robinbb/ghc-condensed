#!/usr/bin/env ruby
# frozen_string_literal: true
#
# A happy grammar action that rebinds a semantic value in a lambda,
# `... >>= \ $1 -> ... $1 ...` or `\ ($1 :: T) ->`, shadows the value
# happy binds (`happy_var_1` in the generated code), an error here. Each
# such lambda binder becomes NAMEn (x1 for $1 by default) together with
# every `$n` from the binder to the end of the enclosing brace block (the
# action, or an inner `do { }`), which is the lambda's body in the grammar
# shapes met. A `$n <-` do binding is listed for a hand edit, since its
# right-hand side still means the outer value.
#
#   ruby tools/hie-rename/grammar-lambdas.rb [--name x] [--dry] FILE.y...
dry = ARGV.delete('--dry')
name = 'x'
if (i = ARGV.index('--name'))
  name = ARGV[i + 1]
  ARGV.slice!(i, 2)
end
LAMBDA = /\\\s*\(?\s*\$(\d+)(?!\d)/
ARGV.each do |f|
  s = File.read(f)
  abort "#{f} already uses #{name}<digit>" if s =~ /(?<![\w'])#{name}\d(?![\w'])/
  n = 0
  pos = 0
  while (m = LAMBDA.match(s, pos))
    k = m[1]
    start = m.begin(0)
    depth = 0
    stop = s.size
    (m.end(0)...s.size).each do |j|
      c = s[j]
      if c == '{' then depth += 1
      elsif c == '}'
        if depth.zero?
          stop = j
          break
        end
        depth -= 1
      end
    end
    body = s[start...stop].gsub(/\$#{k}(?!\d)/, "#{name}#{k}")
    s = s[0...start] + body + s[stop..]
    n += 1
    pos = start + 1
  end
  s.scan(/^.*\$\d+\s*<-.*$/).each { |l| warn "hand #{f}: #{l.strip}" }
  File.write(f, s) unless dry
  puts "#{f}: #{n} lambda(s)"
end
