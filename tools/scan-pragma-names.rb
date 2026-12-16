# frozen_string_literal: true
# Every `{-# NAME` in the tree's sources (the corpus dist and build roots
# apart), by name, with the names this compiler knows set aside: the
# unrecognised ones and the hugs-era ignored set are what the deletion of
# -Wunrecognised-pragmas turns into errors. A text pass: a pragma inside
# a comment or a string counts too, so the lists are checked afterwards.
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
EXTS = %w[.hs .lhs .hsc .hs-boot .hsig .x .y .ly].freeze
KNOWN = %w[line column rules inline inlinable inlineable noinline notinline opaque specialize specialise
           source warning deprecated scc unpack nounpack ann minimal overlaps overlappable overlapping
           incoherent ctype complete options options_ghc options_haddock language].freeze
IGNORED = %w[options_hugs options_nhc98 options_jhc options_yhc options_catch options_derive cfiles contract].freeze
files = Dir.glob(File.join(ROOT, '**', '*'), File::FNM_DOTMATCH).select do |f|
  File.file?(f) && EXTS.include?(File.extname(f)) && f !~ %r{/(\.git|_build[^/]*|external-packages/dist)/}
end
by_name = Hash.new { |h, k| h[k] = Hash.new(0) }
files.each do |f|
  src = File.binread(f)
  next unless src.include?('{-#')
  src.scan(/\{-#\s*([A-Za-z_][A-Za-z_0-9]*)/) do |(name)|
    by_name[name.downcase][f.sub(ROOT + '/', '')] += 1
  end
end
def area(path)
  path.start_with?('external-packages/') ? 'corpus' : 'tree'
end
puts "#{files.size} files"
%w[ignored unknown].each do |kind|
  puts "--- #{kind}"
  by_name.keys.sort.each do |name|
    next if KNOWN.include?(name)
    next unless (kind == 'ignored') == IGNORED.include?(name)
    fs = by_name[name]
    n = fs.values.sum
    areas = fs.keys.group_by { |p| area(p) }.transform_values(&:size)
    puts "  #{name.upcase}: #{n} in #{fs.size} files (#{areas.map { |a, c| "#{a} #{c}" }.join(', ')})"
    fs.keys.sort.first(8).each { |p| puts "      #{p}" }
    puts "      ..." if fs.size > 8
  end
end
