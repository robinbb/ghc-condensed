# Corpus tiers 1 to 3 on a fresh dist (tier 1 with --clean), run inside nix
# develop from the repository root; logs under _build-work/xp-tier*.log.
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
Dir.chdir(ROOT)
[1, 2, 3].each do |n|
  t0 = Time.now
  extra = n == 1 ? ['--clean'] : []
  ok = system('ruby', 'external-packages/check.rb', '--tier', n.to_s, *extra, '--build-root', '_build-lateccs',
              out: "_build-work/xp-tier#{n}.log", err: [:child, :out])
  puts "tier #{n}: #{(Time.now - t0).round} s, exit #{ok ? 0 : 1}"
  $stdout.flush
end
puts "dists now: #{Dir.children('external-packages/dist').sort.join(' ')}"
