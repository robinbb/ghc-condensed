# Files and Lines for the DELETED-WARNINGS.md entry: git diff --numstat
# over the tree except hadrian/, external-packages/ and that file; files
# grouped by top-level area.
Dir.chdir('/home/anon/repos/robinbb/ghc-condensed')
rows = `git diff --numstat -- . ':!hadrian' ':!external-packages' ':!DELETED-WARNINGS.md'`.lines.map(&:split)
add = rows.sum { |r| r[0].to_i }
del = rows.sum { |r| r[1].to_i }
areas = Hash.new(0)
rows.each { |r| areas[r[2].split('/').first] += 1 }
puts "files #{rows.size}: " + areas.sort_by { |a, c| -c }.map { |a, c| "#{a} #{c}" }.join(', ')
puts "lines +#{add} -#{del} (net #{add - del})"
corpus = `git diff --numstat -- external-packages`.lines.size
puts "corpus files #{corpus}"
