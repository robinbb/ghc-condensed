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
# unused.rb) and compiles once more. The other tools of the compiler's bin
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
      # compilation fails with unused-import errors in an alex- or
      # happy-generated module alone, trims those imports and runs it again.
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

      # Up to five rounds: a module that waited on a failing one gets its
      # turn only after that one is healed.
      5.times do
        status, err = run(#{real.inspect})
        exit(status.exitstatus || 1) if status.success?
        exit(status.exitstatus || 1) unless err.include?('[GHC-66111]') || err.include?('[GHC-38856]')
        # unused-import errors: heal them when every failing file is generated
        require #{unused.inspect}
        sites = parse_lines(err.lines(chomp: true), 'ghc-wrapper', root: Dir.pwd)
        files = sites.map { |s| File.expand_path(s['path'].start_with?('/') ? s['path'] : File.join(s['dir'], s['path'])) }.uniq
        generated = files.select do |f|
          File.file?(f) && ((text = File.read(f)).include?('alex_tab_size') || text.include?('-- parser produced by Happy'))
        end
        other_errors = err.scan(/^\\S+:\\d+:\\d+(?:-\\d+)?: error: \\[GHC-(\\d+)\\]/).flatten.reject { |c| %w[66111 38856].include?(c) }
        exit(status.exitstatus || 1) if generated.empty? || generated.size != files.size || !other_errors.empty?
        changed = false
        sites.group_by { |s| File.expand_path(s['path'].start_with?('/') ? s['path'] : File.join(s['dir'], s['path'])) }.each do |f, ss|
          c, _report = trim_file(f, ss, false)
          changed ||= c
        end
        exit(status.exitstatus || 1) unless changed
        $stderr.puts "ghc-wrapper: trimmed the unused template imports of \#{generated.map { |f| File.basename(f) }.join(', ')}; compiling again"
      end
      exec(#{real.inspect}, *ARGV)
    RUBY
  end
end
