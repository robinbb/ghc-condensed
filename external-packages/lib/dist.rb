# frozen_string_literal: true

require 'digest'

# The build directory the corpus driver uses for one compiler: dist/<key>,
# where the key is a digest over the stage 1 compiler binary and its
# package cache, so that a rebuilt compiler never reuses another's build
# products. check.rb builds there; add.rb --fetch reads the import dumps
# of its build from there.
module Dist
  module_function

  def key(build_root)
    ghc = File.join(build_root, 'stage1', 'bin', 'ghc')
    cache = File.join(build_root, 'stage1', 'lib', 'package.conf.d', 'package.cache')
    [ghc, cache].each do |f|
      abort "#{f} not found; run hadrian/build first" unless File.exist?(f)
    end
    digest = Digest::SHA256.new
    digest << File.binread(ghc)
    digest << File.binread(cache)
    digest.hexdigest[0, 12]
  end

  def dir(root, build_root)
    File.join(root, 'dist', key(build_root))
  end
end
