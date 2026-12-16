# the detail block before each "*** unexpected failure" line of a testsuite log
log = ARGV[0]
lines = File.readlines(log, encoding: 'UTF-8', invalid: :replace, undef: :replace)
lines.each_with_index do |l, i|
  next unless l =~ /\A\*\*\* unexpected (failure|stat failure) for (\S+)/
  name = Regexp.last_match(2)
  j = i - 1
  j -= 1 while j >= 0 && lines[j] !~ /\A(\*\*\*|=====>)/
  block = lines[(j + 1)...i]
  keep = block.grep(/error:|Error|Compile failed|Wrong exit|exit code|^[-+](?![-+])|Not in scope|not in scope|panic|Exception|expected|Actual|stat|bytes/).reject { |x| x =~ /HAVE_LIBZSTD/ }
  puts "== #{name} (#{block.size} lines)"
  puts keep.first(10).map { |x| '   ' + x.rstrip[0, 140] }
end
