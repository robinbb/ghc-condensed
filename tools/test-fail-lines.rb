# the informative lines of each failing test's section in a testsuite log
log, *names = ARGV
text = File.read(log, encoding: 'UTF-8', invalid: :replace, undef: :replace)
sections = text.split(/^(?======> )/)
names.each do |n|
  secs = sections.select { |s| s =~ /\A=====> #{Regexp.escape(n)}\(/ }
  puts "== #{n}: #{secs.size} section(s)"
  secs.first(1).each do |s|
    lines = s.lines.grep(/error:|Error|Compile failed|Wrong exit|exit code|^[-+](?![-+])|differs|Not in scope|not in scope|panic|Exception/).reject { |l| l =~ /HAVE_LIBZSTD/ }
    puts lines.first(14).map { |l| '   ' + l.rstrip[0, 150] }
  end
end
