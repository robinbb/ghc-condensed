# frozen_string_literal: true

require 'fileutils'
require 'rbconfig'

# Stock cabal-install writes `{-# LANGUAGE NoRebindableSyntax #-}` into
# every Paths_<pkg> and PackageInfo_<pkg> module it generates for a GHC
# newer than 7.0.1 (Distribution.Simple.Build.PathsModule decides by
# version; the in-tree Cabal consults the compiler's extension list), and
# this compiler rejects the name. The corpus therefore hands cabal a
# wrapper around the compiler that deletes the line from the generated
# modules of every autogen directory a compilation names, then runs the
# compiler. The other tools of the compiler's bin directory are linked
# beside it, since cabal looks for hsc2hs and the rest next to ghc.
module GhcWrap
  def self.install(dir, ghc)
    bin = File.join(dir, 'bin')
    FileUtils.mkdir_p(bin)
    real = File.realpath(ghc)
    Dir.children(File.dirname(real)).each do |tool|
      next if tool == 'ghc'

      link = File.join(bin, tool)
      target = File.join(File.dirname(real), tool)
      next if File.symlink?(link) && File.readlink(link) == target

      FileUtils.rm_f(link)
      File.symlink(target, link)
    end
    wrapper = File.join(bin, 'ghc')
    text = script(real)
    File.write(wrapper, text) unless File.file?(wrapper) && File.read(wrapper) == text
    File.chmod(0o755, wrapper)
    wrapper
  end

  def self.script(real)
    <<~RUBY
      #!#{RbConfig.ruby}
      # frozen_string_literal: true
      # Written by external-packages/lib/ghcwrap.rb (see there): deletes the
      # NoRebindableSyntax pragma cabal writes into the generated modules of
      # the autogen directories named below, then runs the compiler.
      PRAGMA = /^\\{-#\\s*LANGUAGE\\s+NoRebindableSyntax\\s*#-\\}[ \\t]*\\n/
      words = ARGV.flat_map do |a|
        if a.start_with?('@') && File.file?(a[1..])
          File.readlines(a[1..], chomp: true).map { |l| l.strip.sub(/\\A(["'])(.*)\\1\\z/, '\\\\2') }
        else
          [a]
        end
      end
      dirs = words.flat_map { |w| w.sub(/\\A-i/, '').split(':') }
                  .select { |d| File.basename(d) == 'autogen' && File.directory?(d) }.uniq
      dirs.each do |d|
        Dir.glob(File.join(d, '{Paths,PackageInfo}_*.hs')).each do |f|
          text = File.read(f)
          next unless text.match?(PRAGMA)
          # the module's literals rebind to what is in scope: the Prelude import
          # has the names, and fromString comes along for a package whose
          # default-extensions include OverloadedStrings (unused otherwise)
          text = text.sub(PRAGMA, "{-# OPTIONS_GHC -Wno-unused-imports #-}\\n")
          text = text.sub(/^import Prelude\\n/, "import Prelude\\nimport Data.String (fromString)\\n")
          File.write(f, text)
        end
      end
      exec(#{real.inspect}, *ARGV)
    RUBY
  end
end
