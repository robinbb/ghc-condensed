# Delete top-level definitions from Haskell files: for each name its signature,
# equations, INLINE-like pragmas or foreign import, and the comment directly
# above it. A `data`, `newtype` or `type` declaration goes with the type's name.
#   ruby tools/delete-defs.rb FILE NAME...
# It works on text, a group being a line in column 0 with the indented lines
# after it (or a closing bracket in column 0), and never takes a CPP line. A
# name it does not find is reported and nothing is written. Imports the
# definition alone used are left to the build.
file, *names = ARGV
abort 'delete-defs.rb FILE NAME...' unless file && !names.empty?
l = File.read(file).lines
top = ->(s) { s =~ /\A[^\s#]/ }
comment = Array.new(l.size, false) # inside or on a comment line
depth = 0
l.each_with_index do |s, i|
  open = depth.positive?
  s.scan(/\{-(?!#)|(?<!#)-\}/) { |t| depth += t == '{-' ? 1 : -1 }
  comment[i] = open || s =~ /\A(--|\{-(?!#))/ ? true : false
end
drop = Array.new(l.size, false)
names.each do |n|
  q = /(?<![\w'])#{Regexp.escape(n)}(?![\w'])/
  starts = l.each_index.select do |i|
    s = l[i]
    next if comment[i] || !top[s]
    n =~ /\A\W/ ? s =~ /\A(\(#{Regexp.escape(n)}\)|\w+\s+#{Regexp.escape(n)}\s)/ || s =~ /\Atype family .*\s#{Regexp.escape(n)}\s/
                : s =~ /\A#{q}/ || s =~ /\A\{-# *(INLINE|NOINLINE|INLINABLE|INLINEABLE)( *\[[^\]]*\])? +#{q}/ ||
                  s =~ /\A(data|newtype|type|class)( family)? +#{q}/ || (s =~ /\Aforeign import/ && (s + (l[i + 1] =~ /\A\s/ ? l[i + 1] : '')) =~ /#{q}\s*::/)
  end
  abort "#{file}: #{n} not found" if starts.empty?
  starts.each do |i|
    j = i + 1
    j += 1 while j < l.size && !comment[j] && l[j] !~ /\A#/ && (l[j] =~ /\A(\s|[\])}])/ || l[j] =~ /\A *\n/)
    j -= 1 while l[j - 1] =~ /\A\s*\n/
    (i...j).each { |k| drop[k] = true }
    next if l[i] =~ /\Aforeign/ || drop[i - 1]
    k = i - 1
    # a separator line (-----) is a section's, not the definition's
    while k >= 0 && comment[k] && l[k] !~ /\A-{5,}/
      drop[k] = true
      k -= 1
    end
  end
end
out = []
l.each_with_index do |s, i|
  next if drop[i]
  # blank lines on both sides of a deletion leave one side's
  next if s =~ /\A\s*\n/ && i.positive? && drop[(0...i).to_a.reverse.find { |k| l[k] !~ /\A\s*\n/ } || 0] && (out.empty? || out.last =~ /\A\s*\n/)
  out << s
end
File.write(file, out.join)
puts "#{file}: #{names.size} names, #{drop.count(true)} lines"
