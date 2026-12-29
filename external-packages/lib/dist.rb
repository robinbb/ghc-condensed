# frozen_string_literal: true

require 'openssl'

# The build directory the corpus driver uses for one compiler: dist/<key>,
# where the key is a digest over the stage 1 compiler binary, its package
# caches and every library and C header it is installed with, so that a
# rebuilt compiler never reuses another's build products. The binary and the
# caches are not enough: the binary links the compiler library (libHSghc) and
# the others dynamically, and a cache records a library's ABI hash, which
# covers neither C code (the rts is all C and Cmm) nor the body of a function
# whose unfolding is not exposed. check.rb builds there; add.rb --fetch reads
# the import dumps of its build from there.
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
    # The directory Hadrian installs the libraries in, <arch>-<os>-ghc-<version>.
    # It is found by name, as a fully static compiler has no shared library.
    libs = Dir.glob(File.join(build_root, 'stage1', 'lib', '*-ghc-*')).select { |d| File.directory?(d) }
    [ghc, cache].each do |f|
      abort "#{f} not found; run hadrian/build first" unless File.exist?(f)
    end
    abort "expected one library directory under #{build_root}/stage1/lib, found #{libs.size}" unless libs.size == 1
    private_cache = File.join(cabal_install_db(build_root), 'package.cache')
    files = [ghc, cache]
    files << private_cache if File.exist?(private_cache)
    digest = OpenSSL::Digest.new('SHA256')
    (files + libraries(libs.first)).each do |f|
      # the path as well, so that a library moved or renamed counts
      digest << f.delete_prefix("#{build_root}/") << "\0" << OpenSSL::Digest::SHA256.file(f).digest
    end
    digest.hexdigest[0, 12]
  end

  # Whether the compiler is the fully static one, which has no shared library.
  def static?(build_root)
    libs = Dir.glob(File.join(build_root, 'stage1', 'lib', '*-ghc-*'))
    libs.any? && libs.none? { |d| Dir.glob('**/*.so', base: d).any? }
  end

  # Every archive, shared library and header under the directory Hadrian
  # installs the libraries in (2.2 GB, 1.5 s to hash; the digest library's own
  # SHA-256 takes four times as long). The interface files are left out: the
  # ABI hash covers what matters in them, and they change with a comment.
  def libraries(dir)
    Dir.glob('**/*.{a,so,h}', base: dir).sort.map { |f| File.join(dir, f) }
  end

  def dir(root, build_root)
    File.join(root, 'dist', key(build_root))
  end
end
