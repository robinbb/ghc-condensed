require_relative '/home/anon/repos/robinbb/ghc-condensed/external-packages/lib/manifest'
m = Manifest.load
paths = m.packages.map { |p| p['path'] }.compact.uniq
paths += Dir.glob('external-packages/projects/*/vendored/*').map { |d| d.sub('external-packages/', '') }
puts paths.sort
