# The corpus files this round edited beyond the strip: the working copy
# differs from HEAD stripped. Writes the list to ARGV[0].
require '/home/anon/repos/robinbb/ghc-condensed/external-packages/lib/strip.rb'
Dir.chdir('/home/anon/repos/robinbb/ghc-condensed')
files = `git diff --name-only HEAD -- external-packages`.split
files.reject! { |f| f =~ %r{\Aexternal-packages/(lib/|[^/]+\.rb\z|manifest\.yaml\z)} }
edited = files.select do |f|
  next true unless File.exist?(f)
  head = `git show HEAD:#{f}`.b
  stripped = Strip.text(head, Strip::REMOVED, Strip::RENAMED, cabal: f.end_with?('.cabal'))
  stripped != File.binread(f)
end
File.write(ARGV[0], edited.join("\n") + "\n")
puts "#{files.size} changed, #{edited.size} beyond the strip"
