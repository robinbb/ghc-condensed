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
    # An installed compiler has ghc-pkg-VERSION beside ghc as well, and
    # doctest's cabal-doctest finds ghc-pkg by that name; Hadrian's bin
    # directory has the plain name only.
    version = IO.popen([real, '--numeric-version'], &:read).strip
    link = File.join(bin, "ghc-pkg-#{version}")
    target = File.join(File.dirname(real), 'ghc-pkg')
    unless File.symlink?(link) && File.readlink(link) == target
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
      # Its stdin and stdout are the wrapper's own: GHCi reads its commands
      # from stdin (cabal-testsuite's harness drives ghc --interactive
      # through a pipe), and a closed stdin ended every such session at
      # once, from 2026-11-30 until 2026-12-15.
      def run(real)
        err = +''
        r, w = IO.pipe
        pid = Process.spawn(real, *ARGV, err: w)
        w.close
        r.each_line { |l| err << l; $stderr.write(l) }
        r.close
        _, status = Process.wait2(pid)
        [status, err]
      end

      # A file alex or happy wrote: only those are healed (alex_base rather
      # than alex_tab_size alone, which a heal may have deleted).
      def generated?(f)
        File.file?(f) && ((text = File.read(f)).include?('alex_base') || text.include?('alex_tab_size') || text.include?('-- parser produced by Happy'))
      end

      # Up to five rounds: a module that waited on a failing one gets its
      # turn only after that one is healed.
      # The rest of a deleted block: its indented lines, and a CPP directive
      # whose next non-directive line is indented (alex's wrapper template
      # keeps its #ifdefs inside a definition, runAlex's user-state field).
      def block_end(lines, i)
        while i < lines.size
          if lines[i] =~ /\\A[ \\t]/
            i += 1
          elsif lines[i].start_with?('#')
            j = i
            j += 1 while j < lines.size && lines[j].start_with?('#')
            break unless j < lines.size && lines[j] =~ /\\A[ \\t]/
            i = j
          else
            break
          end
        end
        i
      end
      # An unused import reported at a grammar (.x, .y) through the LINE
      # pragma of the lexer or parser generated from it: a template-only
      # import the fork's import pass listed (uncurry for alex's utf8Encode),
      # unused once the template binding is deleted. The site moves to the
      # generated file, found under the -i directories by the pragma naming
      # the grammar, at the physical line the pragma maps the reported one to;
      # trim_file still checks the quoted source line there.
      # The arguments, with a response file (cabal writes one for a long
      # command line, `@file`, one argument per line, quoted when needed)
      # read in.
      def ghc_args
        ARGV.flat_map do |a|
          next [a] unless a.start_with?('@') && File.file?(a[1..])
          File.read(a[1..]).scan(/"((?:[^"\\\\]|\\\\.)*)"|(\\S+)/).map { |q, w| q ? q.gsub(/\\\\(.)/, '\\1') : w }
        end
      end

      def remap_grammar_site(s)
        return false if s['path'].start_with?('/') || s['path'] !~ /\\.(x|y|ly)\\z/
        dirs = ghc_args.filter_map { |a| a[/\\A-i(.+)\\z/, 1] } + ['.']
        base = File.basename(s['path']).sub(/\\.[^.]+\\z/, '')
        dirs.each do |d|
          Dir.glob(File.join(d, '**', "\#{base}.hs")).each do |g|
            next unless generated?(g)
            lines = File.readlines(g)
            phys = nil
            lines.each_with_index do |l, i|
              m = l.match(/\\A\\{-# LINE (\\d+) "(.*)" #-\\}/) or next
              next unless m[2] == s['path']
              n = m[1].to_i
              next if s['line'] < n
              cand = i + 1 + (s['line'] - n)
              next if lines[(i + 1)...cand].any? { |x| x.start_with?('{-# LINE') }
              phys = cand
            end
            next unless phys
            s['path'] = File.expand_path(g)
            s['line'] = phys + 1
            # GHC quotes the generated file's physical line under the grammar's
            # number, another line, so the quoted text cannot vouch for the site
            s['source'] = nil
            return true
          end
        end
        false
      end

      HEALED = %w[66111 38856 93741 04924 53633 40910 04214].freeze
      # A GHCi session (cabal-testsuite's servers, cabal repl) heals nothing,
      # so the compiler replaces the wrapper: a wrapper between them dies of
      # the SIGINT a harness sends the process group to stop a session, which
      # GHCi swallows, and GHCi's stderr was then a pipe without a reader.
      exec(#{real.inspect}, *ARGV) if ghc_args.include?('--interactive')
      5.times do
        status, err = run(#{real.inspect})
        exit(status.exitstatus || 1) if status.success?
        codes = err.scan(/^\\S+:\\d+:\\d+(?:-\\d+)?: error: \\[GHC-(\\d+)\\]/).flatten
        exit(status.exitstatus || 1) if codes.empty? || !(codes - HEALED).empty?
        healed = []
        # a warning flag this compiler lacks, or the -fno-warn- spelling it no
        # longer has (GHC-04924), in the OPTIONS_GHC pragma of a generated
        # module: the alex on the PATH writes -fno-warn-unused-imports
        err.scan(/^(\\S+):(\\d+):\\d+(?:-\\d+)?: error: \\[GHC-(?:93741|04924)\\]\\n[ \\t]*(?:unrecognised warning flag|Unknown flag in  \\{-# OPTIONS_GHC #-\\} pragma): (\\S+)/).each do |path, line, flag|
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
        # an identity conversion (GHC-04214, an error in this compiler) in a
        # generated module: alex's template writes `case fromIntegral c of`
        # for every lexer, an identity when the lexer's alexGetByte yields
        # an Int, so the call goes from the generated line
        err.scan(/^(\\S+):(\\d+):\\d+(?:-\\d+)?: error: \\[GHC-04214\\]/).each do |path, line|
          f = File.expand_path(path, Dir.pwd)
          next unless generated?(f)
          lines = File.readlines(f)
          i = line.to_i - 1
          l = lines[i]&.sub(/(?<![\\w'.])(?:fromIntegral|realToFrac|toInteger|toRational)\\s+(?=[A-Za-z_(])/, '')
          next if l.nil? || l == lines[i]
          lines[i] = l
          File.write(f, lines.join)
          healed << "an identity conversion from \#{File.basename(f)}"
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
        # a template binding the generated code never uses (alex's left-context
        # predicates, happy's happyFmap1, the happyOut accessor of a nonterminal
        # no action reads): an unexported, unused top-level binding is an error
        # in this compiler, so its declaration group goes (the signature, the
        # equations with their continuation lines, an INLINE pragma, its entry
        # in a comma-separated signature); happy's coerce mode also declares
        # a newtype whose constructor nothing applies, so the token injector
        # applies it (the template's note wants the newtype kept)
        err.scan(/^(\\S+):\\d+:\\d+(?:-\\d+)?: error: \\[GHC-40910\\]\\n[ \\t]*Defined but not used:\\s*(?:\\n[ \\t]*)?(data constructor |type constructor or class |record field of \\S+ )?‘([^’]+)’/).each do |path, kind, name|
          f = File.expand_path(path, Dir.pwd)
          next unless generated?(f)
          lines = File.readlines(f)
          out = []
          changed = false
          i = 0
          while i < lines.size
            l = lines[i]
            sig, ty = l.split(' :: ', 2)
            if kind.to_s.start_with?('data') && name == 'HappyAbsSyn' && l == "happyInTok x = Happy_GHC_Exts.unsafeCoerce# x\\n"
              out << "happyInTok x = HappyAbsSyn (Happy_GHC_Exts.unsafeCoerce# x)\\n"; changed = true; i += 1
            elsif kind.nil? && ty && sig.include?(',') && (parts = sig.split(',').map(&:strip)).all? { |x| x =~ /\\A[A-Za-z0-9_']+\\z/ } && parts.include?(name)
              kept = parts - [name]
              out << "\#{kept.join(', ')} :: \#{ty}" unless kept.empty?
              changed = true; i += 1
            elsif kind.nil? && (l[/\\A[A-Za-z0-9_']+/] == name || l =~ /\\A\\(?[A-Za-z0-9_']+\\s+`\#{Regexp.escape(name)}`\\s/ || l =~ /\\A\\{-#\\s*(?:NO)?INLIN(?:E|ABLE)\\s+\#{Regexp.escape(name)}\\s*#-\\}\\s*\\z/)
              # a plain, an infix (alex's `andBegin`) or a pragma line of the name
              changed = true; i += 1
              i = block_end(lines, i)
            elsif kind.to_s.start_with?('type') && l =~ /\\A(?:type|newtype|data)\\s+\#{Regexp.escape(name)}(?![A-Za-z0-9_'])/
              # a type synonym of the wrapper template (alex's Byte)
              changed = true; i += 1
              i = block_end(lines, i)
            else
              out << l; i += 1
            end
          end
          next unless changed
          File.write(f, out.join)
          healed << "the unused template binding \#{name} of \#{File.basename(f)}"
        end
        if codes.include?('66111') || codes.include?('38856')
          # unused-import errors: trim them when every failing file is generated
          require #{unused.inspect}
          sites = parse_lines(err.lines(chomp: true), 'ghc-wrapper', root: Dir.pwd)
          sites.each do |s|
            next if generated?(File.expand_path(s['path'].start_with?('/') ? s['path'] : File.join(s['dir'], s['path'])))
            next if remap_grammar_site(s)
            $stderr.puts "ghc-wrapper: no generated file maps \#{s['path']}:\#{s['line']} (cwd \#{Dir.pwd}; -i \#{ghc_args.grep(/\\A-i./).join(' ')})" if s['path'] =~ /\\.(x|y|ly)\\z/
          end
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
