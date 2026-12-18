#!/usr/bin/env ruby
# frozen_string_literal: true
#
# After grammar-lambdas.rb: inside a lambda that rebound $K, where K is the
# rule's last symbol, happy's $> meant the rebound value too, so it becomes
# xK there (same length, positions kept).
#
#   grammar-last.rb FILE.y
f = ARGV[0]
s = File.read(f)
n = 0
s.to_enum(:scan, /\\\s*\(?\s*x(\d+)\b/).map { Regexp.last_match }.each do |m|
  k = m[1].to_i
  start = m.begin(0)
  depth = 0
  stop = s.size
  (m.end(0)...s.size).each do |j|
    c = s[j]
    if c == '{' then depth += 1
    elsif c == '}'
      if depth.zero? then stop = j; break end
      depth -= 1
    end
  end
  body = s[start...stop]
  next unless body.include?('$>')
  open = s.rindex(/\{[%^]*/, start)
  alt = s.rindex(/^\s*(?:\||:|[a-z_][\w()]*\s*(?:::.*)?:)/, open)
  prod = s[alt...open].sub(/--[^\n]*/, '').sub(/\A\s*[a-z_][\w()]*\s*::.*?\}\s*/m, '').sub(/\A\s*(?:[a-z_][\w()]*\s*)?[|:]/, '')
  toks = prod.split
  toks = toks.each_with_index.reject { |t, i| t.start_with?('%') || (i > 0 && toks[i - 1] == '%prec') }.map(&:first)
  next unless toks.size == k
  s[start...stop] = body.gsub('$>', "x#{k}")
  n += 1
end
File.write(f, s)
puts "#{n} bodies"
