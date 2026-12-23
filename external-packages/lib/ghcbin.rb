# frozen_string_literal: true

require 'fileutils'

# The corpus hands cabal the compiler through a bin directory of the dist,
# which check.rb also puts first on the PATH of the test suites: it links
# every tool of the compiler's bin directory but ghc, since cabal looks for
# hsc2hs and the rest next to ghc, and ghc is a script that execs the
# compiler. A link would not do: doctest's cabal-doctest resolves the link
# and looks for ghc-pkg-VERSION beside the target, which Hadrian's bin
# directory lacks. Until 2026-12-22 that script was a wrapper that
# repaired the lexers and parsers alex and happy wrote; the corpus copies
# of both now write modules this compiler accepts as they are.
module GhcBin
  def self.install(dir, ghc)
    bin = File.join(dir, 'bin')
    FileUtils.mkdir_p(bin)
    real = File.realpath(ghc)
    Dir.children(File.dirname(real)).each do |tool|
      next if tool == 'ghc'

      link(File.join(bin, tool), File.join(File.dirname(real), tool))
    end
    # An installed compiler has ghc-pkg-VERSION beside ghc as well, and
    # doctest's cabal-doctest finds ghc-pkg by that name; Hadrian's bin
    # directory has the plain name only.
    version = IO.popen([real, '--numeric-version'], &:read).strip
    link(File.join(bin, "ghc-pkg-#{version}"), File.join(File.dirname(real), 'ghc-pkg'))
    script = File.join(bin, 'ghc')
    text = "#!/bin/sh\nexec '#{real}' \"$@\"\n"
    unless File.file?(script) && !File.symlink?(script) && File.read(script) == text
      FileUtils.rm_f(script)
      File.write(script, text)
    end
    File.chmod(0o755, script)
    script
  end

  # A symbolic link at path to target, replacing whatever is there.
  def self.link(path, target)
    return if File.symlink?(path) && File.readlink(path) == target

    FileUtils.rm_f(path)
    File.symlink(target, path)
  end
end
