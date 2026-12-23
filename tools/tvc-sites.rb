# Sites of -Wterm-variable-capture (GHC-54201) in a log: path, line, col of
# the signature and the type variable's name. Paths are repo-relative as
# Hadrian prints them, or resolved against a cabal log's package directory
# when one is given as `--base DIR`. Prints path<TAB>line<TAB>col<TAB>name.
require 'set'
base = nil
if (i = ARGV.index('--base'))
  base = ARGV[i + 1]
  ARGV.slice!(i, 2)
end
sites = Set.new
ARGV.each do |log|
  lines = File.readlines(log, encoding: 'UTF-8', invalid: :replace).map(&:scrub)
  lines.each_with_index do |l, i|
    m = l.match(/\A(\S+?\.l?hs(?:-boot)?):(\d+):(\d+)(?:-\d+)?: (?:warning|error): \[GHC-54201\]/) or next
    var = lines[i + 1].to_s[/The type variable ‘([^’]+)’/, 1] or next
    path = base ? File.expand_path(m[1], base) : m[1]
    sites << [path, m[2].to_i, m[3].to_i, var]
  end
end
sites.sort.each { |s| puts s.join("\t") }
