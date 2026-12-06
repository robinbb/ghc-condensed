# frozen_string_literal: true

require 'fileutils'
require 'rbconfig'

# Stock cabal-install writes `{-# LANGUAGE NoRebindableSyntax #-}` into
# every Paths_<pkg> and PackageInfo_<pkg> module it generates for a GHC
# newer than 7.0.1 (Distribution.Simple.Build.PathsModule decides by
# version; the in-tree Cabal consults the compiler's extension list), and
# this compiler rejects the name. The corpus therefore hands cabal a
# wrapper around the compiler that replaces the line in the generated
# modules of every autogen directory a compilation names, then runs the
# compiler. The wrapper also heals the other generated code a build makes:
# alex and happy write a fixed block of imports into every lexer and parser,
# and an unused import is an error in this compiler, so when a compilation
# fails with nothing but unused-import errors in a generated module, the
# wrapper trims those imports from the generated file (prelude-imports/
# unused.rb) and compiles once more; and the alex on the PATH, which
# generates alex's own lexer, writes an OPTIONS_GHC pragma with
# -fno-warn-unused-imports, a flag this compiler rejects, so a removed
# warning flag in a generated module's pragma is dropped the same way.
# happy also ends the token case of every parser with a wildcard
# alternative, and a redundant match is an error in this compiler, so
# when a grammar's token patterns cover every token the wrapper deletes
# that alternative (purescript's CST parser).
# The other tools of the compiler's bin
# directory are linked beside it, since cabal looks for hsc2hs and the rest
# next to ghc.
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
    unused = File.expand_path('../../prelude-imports/unused.rb', __dir__)
    <<~RUBY
      #!#{RbConfig.ruby}
      # frozen_string_literal: true
      # Written by external-packages/lib/ghcwrap.rb (see there): replaces the
      # NoRebindableSyntax pragma cabal writes into the generated modules of
      # the autogen directories named below, runs the compiler, and when the
      # compilation fails with nothing but unused-import errors, removed
      # warning flags or happy's unreachable wildcard alternative in alex- or
      # happy-generated modules, heals those files and runs it again.
      require 'open3'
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
          # has the names, and the overloaded literal extensions a package may
          # enable by default are switched off here, so no fromString or
          # fromListN import is needed (an unused import is an error)
          text = text.sub(PRAGMA, "{-# LANGUAGE NoOverloadedStrings #-}\\n{-# LANGUAGE NoOverloadedLists #-}\\n")
          File.write(f, text)
        end
      end

      # Run the compiler, passing its output through and keeping its stderr.
      def run(real)
        err = +''
        status = nil
        Open3.popen3(real, *ARGV) do |i, o, e, w|
          i.close
          t1 = Thread.new { IO.copy_stream(o, $stdout) }
          t2 = Thread.new { e.each_line { |l| err << l; $stderr.write(l) } }
          t1.join; t2.join
          status = w.value
        end
        [status, err]
      end

      # A file alex or happy wrote: only those are healed.
      def generated?(f)
        File.file?(f) && ((text = File.read(f)).include?('alex_tab_size') || text.include?('-- parser produced by Happy'))
      end

      # Up to five rounds: a module that waited on a failing one gets its
      # turn only after that one is healed.
      HEALED = %w[66111 38856 93741 53633].freeze
      5.times do
        status, err = run(#{real.inspect})
        exit(status.exitstatus || 1) if status.success?
        codes = err.scan(/^\\S+:\\d+:\\d+(?:-\\d+)?: error: \\[GHC-(\\d+)\\]/).flatten
        exit(status.exitstatus || 1) if codes.empty? || !(codes - HEALED).empty?
        healed = []
        # a warning flag this compiler lacks, in the OPTIONS_GHC pragma of a
        # generated module: the alex on the PATH writes -fno-warn-unused-imports
        err.scan(/^(\\S+):(\\d+):\\d+(?:-\\d+)?: error: \\[GHC-93741\\]\\n[ \\t]*unrecognised warning flag: (\\S+)/).each do |path, line, flag|
          f = File.expand_path(path, Dir.pwd)
          next unless generated?(f)
          lines = File.readlines(f)
          i = line.to_i - 1
          next unless lines[i]&.include?(flag)
          l = lines[i].sub(/[ \\t]*\#{Regexp.escape(flag)}(?=[ \\t#])/, '')
          l = "\\n" if l.match?(/\\A\\{-#\\s*OPTIONS_GHC\\s*#-\\}\\s*\\z/)
          lines[i] = l
          File.write(f, lines.join)
          healed << "\#{flag} from \#{File.basename(f)}"
        end
        # the wildcard alternative happy writes at the end of the token case,
        # redundant when the grammar's token patterns cover every token: a
        # redundant match is an error in this compiler
        err.scan(/^(\\S+):(\\d+):\\d+(?:-\\d+)?: error: \\[GHC-53633\\]/).each do |path, line|
          f = File.expand_path(path, Dir.pwd)
          next unless generated?(f)
          lines = File.readlines(f)
          i = line.to_i - 1
          next unless lines[i]&.match?(/\\A\\s*_ -> happyError' \\((?:tk|\\(tk:tks\\)), \\[\\]\\)\\s*\\z/)
          lines.delete_at(i)
          File.write(f, lines.join)
          healed << "the wildcard token alternative of \#{File.basename(f)}"
        end
        if codes.include?('66111') || codes.include?('38856')
          # unused-import errors: trim them when every failing file is generated
          require #{unused.inspect}
          sites = parse_lines(err.lines(chomp: true), 'ghc-wrapper', root: Dir.pwd)
          by_file = sites.group_by { |s| File.expand_path(s['path'].start_with?('/') ? s['path'] : File.join(s['dir'], s['path'])) }
          if !by_file.empty? && by_file.keys.all? { |f| generated?(f) }
            by_file.each do |f, ss|
              c, _report = trim_file(f, ss, false)
              healed << "the unused template imports of \#{File.basename(f)}" if c
            end
          end
        end
        exit(status.exitstatus || 1) if healed.empty?
        $stderr.puts "ghc-wrapper: dropped \#{healed.join(', ')}; compiling again"
      end
      exec(#{real.inspect}, *ARGV)
    RUBY
  end
end
