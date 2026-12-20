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

  # The package database of the libraries Hadrian builds for cabal-install
  # beside the compiler's global one (Note [The cabal-install package
  # database] in hadrian/src/Context.hs). The corpus uses them as installed
  # packages, as it uses the boot libraries, so every cabal and ghc call of
  # its tools passes this database on top of the global one.
  def cabal_install_db(build_root)
    File.join(build_root, 'stage1', 'lib', 'cabal-install.conf.d')
  end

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
    private_cache = File.join(cabal_install_db(build_root), 'package.cache')
    digest << File.binread(private_cache) if File.exist?(private_cache)
    digest.hexdigest[0, 12]
  end

  def dir(root, build_root)
    File.join(root, 'dist', key(build_root))
  end
end
