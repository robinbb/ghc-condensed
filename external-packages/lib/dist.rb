# frozen_string_literal: true

require 'digest'

# The build directory the corpus driver uses for one compiler: dist/<key>,
# where the key is a digest over the stage 1 compiler binary, the compiler
# library it links (libHSghc, where a typechecker change lands while the
# binary stays byte for byte the same) and its package cache, so that a
# rebuilt compiler never reuses another's build products. check.rb builds
# there; add.rb --fetch reads the import dumps of its build from there.
module Dist
  module_function

  def key(build_root)
    ghc = File.join(build_root, 'stage1', 'bin', 'ghc')
    cache = File.join(build_root, 'stage1', 'lib', 'package.conf.d', 'package.cache')
    # the compiler package is ghc-<version>-inplace; ghc-boot, ghc-internal
    # and the other ghc-* packages have a letter after the dash
    libs = Dir.glob(File.join(build_root, 'stage1', 'lib', '*', 'libHSghc-*.so'))
              .select { |f| File.basename(f).match?(/\AlibHSghc-\d[^-]*-inplace-ghc[^-]*\.so\z/) }
    [ghc, cache].each do |f|
      abort "#{f} not found; run hadrian/build first" unless File.exist?(f)
    end
    abort "expected one compiler library under #{build_root}/stage1/lib, found #{libs.size}" unless libs.size == 1
    digest = Digest::SHA256.new
    digest << File.binread(ghc)
    digest << File.binread(libs.first)
    digest << File.binread(cache)
    digest.hexdigest[0, 12]
  end

  def dir(root, build_root)
    File.join(root, 'dist', key(build_root))
  end
end
