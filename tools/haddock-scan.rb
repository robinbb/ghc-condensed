# frozen_string_literal: false
# The misplaced documentation comments of the files given on stdin (one
# path per line): parse each one-shot with -haddock (-c -fno-code, from its
# own directory), so the parser's diagnostics print even when renaming
# then fails on a missing import, and collect the GHC-94458 and GHC-05641
# sites, which are errors under -haddock since 2026-12-17 (with an older
# compiler, add -Winvalid-haddock to EXTRA_FLAGS). Writes OUTDIR/sites.txt
# (path:line:col TAB code) and OUTDIR/parsefail.txt, whose files hide
# their sites. Re-scan after every rewrite: a plain comment can expose the
# doc lines it had absorbed.
#   haddock-scan.rb GHC OUTDIR [EXTRA_FLAGS...] < files
require 'open3'
require 'fileutils'
ghc, out, *extra = ARGV
ghc = File.expand_path(ghc)
out = File.expand_path(out)
FileUtils.mkdir_p(out)
files = $stdin.read.split("\n").reject(&:empty?)
             .map { |f| File.expand_path(f) }
sites = []
fails = []
q = Queue.new
files.each_with_index { |f, i| q << [f, i] }
m = Mutex.new
Array.new(24) do
  Thread.new do
    until q.empty?
      f, i = q.pop(true) rescue break
      tmp = File.join(out, 'tmp', i.to_s)
      FileUtils.mkdir_p(tmp)
      o, _ = Open3.capture2e(ghc, '-c', '-fno-code', '-haddock', '-w',
                             '-outputdir', tmp,
                             "-i#{File.dirname(f)}", *extra, f,
                             chdir: File.dirname(f))
      s = o.lines.grep(/\[GHC-(94458|05641)\]/).map do |l|
        l =~ /\A(\S+?):(\d+):(\d+)(?:-\d+)?:.*\[GHC-(\d+)\]/
        "#{f}:#{$2}:#{$3}\t#{$4}"
      end
      parse_fail = o =~ /error: \[GHC-58481\]|parse error|lexical error/
      m.synchronize do
        sites.concat(s)
        fails << "#{f}\t#{o.lines.grep(/error/).first&.strip}" if parse_fail
      end
    end
  end
end.each(&:join)
File.write(File.join(out, 'sites.txt'), sites.sort.uniq.join("\n") + "\n")
File.write(File.join(out, 'parsefail.txt'), fails.sort.join("\n") + "\n")
puts "#{files.size} files, #{sites.uniq.size} sites in " \
     "#{sites.map { |s| s.split(':').first }.uniq.size} files, " \
     "#{fails.size} parse failures"
