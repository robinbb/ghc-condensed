#!/usr/bin/env ruby
# frozen_string_literal: true
# typecheck.rb: the fields of the `common` stanzas a component imports are
# read before the component's own (purescript's `common defaults` carries
# its default-extensions, without which its sources do not parse). Exact
# replacement of the field loop; aborts on a miss.
p = '/home/anon/repos/robinbb/ghc-condensed/external-packages/typecheck.rb'
s = File.read(p)
old = s[/^fields = Hash\.new \{ \|h, k\| h\[k\] = \[\] \}\n.*?^end\n(?=words = )/m] or abort 'no field loop'
new = <<-'RUBY'
# the stanza's lines, with the `common` stanzas it imports before them
# (purescript's `common defaults` carries its default-extensions)
seg = lines[(start + 1)...stop]
seg.grep(/\A\s*import\s*:\s*(.+)\z/i) { Regexp.last_match(1) }.flat_map { |v| v.split(',').map(&:strip) }.reverse_each do |name|
  ci = lines.index { |l| l =~ /\Acommon\s+#{Regexp.escape(name)}\s*\z/i } or abort "no common stanza #{name} in #{cabal}"
  cstop = ((ci + 1)...lines.size).find { |k| lines[k] =~ /\A[A-Za-z]/ && lines[k] !~ /\A[A-Za-z-]+\s*:/ } || lines.size
  seg = lines[(ci + 1)...cstop] + seg
end
fields = Hash.new { |h, k| h[k] = [] }
i = 0
n = seg.size
while i < n
  l = seg[i]
  # a condition on the os, the arch or the compiler version that does not
  # hold here: skip its block (an else block after it is then read like
  # any other lines); any other condition is taken as true
  if (c = l.match(/\A(\s*)if\s+(.+?)\s*\z/)) && holds_here.call(c[2]) == false
    ind = c[1].size
    j = i + 1
    j += 1 while j < n && (seg[j].strip.empty? || seg[j][/\A\s*/].size > ind)
    i = j
    next
  end
  if (m = l.match(/\A\s*([A-Za-z-]+)\s*:(.*)\z/)) && l !~ /\A\s*(if|else)\b/
    name = m[1].downcase
    val = +m[2]
    ind = l[/\A\s*/].size
    j = i + 1
    while j < n && (seg[j].strip.empty? || seg[j][/\A\s*/].size > ind) && seg[j] !~ /\A\s*(if|else)\b/
      val << ' ' << seg[j].strip
      j += 1
    end
    fields[name] << val.gsub(/--.*\z/, '').strip
    i = j
  else
    i += 1
  end
end
RUBY
File.write(p, s.sub(old) { new })
puts "edited #{p}"
