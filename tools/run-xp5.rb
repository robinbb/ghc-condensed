# The final corpus run of the partial-list-functions removal: the dist of
# this compiler removed first (guarded: a twelve-hex-digit directory under
# external-packages/dist whose name is the digest of the build root's
# compiler, recomputed here as check.rb does), then tiers 1 to 3, each as
# its own invocation, for timings comparable with the previous removal's
# fresh-dist run. Run inside nix develop from the repository root.
require 'fileutils'
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
Dir.chdir(ROOT)
BR = '_build-lateccs'
require_relative '../external-packages/lib/dist'
d = Dist.key(BR)
dist = File.join('external-packages', 'dist', d)
abort "digest dir #{dist} is not a dist dir" unless d =~ /\A[0-9a-f]{12}\z/ && File.directory?(dist) && File.directory?(File.join(dist, 'logs'))
puts "removing #{dist}"
FileUtils.rm_rf(dist)
[1, 2, 3].each do |n|
  t0 = Time.now
  ok = system('ruby', 'external-packages/check.rb', '--tier', n.to_s, '--build-root', BR,
              out: "_build-work/xp-final-tier#{n}.log", err: [:child, :out])
  puts "tier #{n}: #{(Time.now - t0).round} s, exit #{ok ? 0 : 1}"
  $stdout.flush
end
puts "dists now: #{Dir.children('external-packages/dist').sort.join(' ')}"
