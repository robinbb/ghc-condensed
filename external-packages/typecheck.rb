#!/usr/bin/env ruby
# frozen_string_literal: true
#
# Typecheck the library of a built corpus package against its dist, with
# -w and the given warning flags forced, to find the sites a pragma, a
# `-w` or a cabal ghc-options line hid from the build logs (what the
# strip then removes). The command is rebuilt from the plan (the
# dependencies, by unit id), the dist (cabal_macros.h, the generated
# modules) and the cabal file's library stanza (source dirs, extensions,
# cpp options, include dirs, modules); a conditional is taken as true, an
# `os`, `arch` or `impl(ghc ..)` one evaluated for this machine and the
# plan's compiler, a `flag(..)` one from the plan's flags for the package
# (git-annex's botan), and a listed module without a source is dropped. Every warning and error
# the compiler prints is listed with its first line of detail; under -w
# the warnings are those of the forced flags. A module whose OPTIONS_GHC
# pragma says `-w` or names a forced flag is typechecked through a copy
# with that mention dropped, in a directory searched before the sources,
# since a pragma applies after the command line.
#
#   ruby external-packages/typecheck.rb DIST PROJECT|- PKG[:COMP] FLAG...
#
# DIST is a corpus dist, PROJECT one of its projects (libtests, cabal,
# purescript) or `-` for the main root, PKG the package name in that
# plan, COMP its library (the default), `lib:NAME` (a sub-library),
# `test:NAME`, `exe:NAME` or `bench:NAME` as the plan configured it, and FLAG a warning flag to force
# (`-Wdodgy-exports`), or any other option to pass. The
# compiler is the dist's (the built stage 1), or the one TYPECHECK_GHC
# names (the stage0 compiler of a build in progress, to scan the corpus for
# a new error before the build completes). TYPECHECK_GENERATED names a
# directory searched before all others, for the modules regenerated from an
# edited grammar, which the dist still has as they were. Run from the repository
# root; the output is kept under _build-work/typecheck/.
require 'json'
require 'open3'
require 'fileutils'

R = File.expand_path('..', __dir__)
GHC = ENV['TYPECHECK_GHC'] || File.join(R, '_build/stage1/bin/ghc')
dist, project, spec, *flags = ARGV
abort 'typecheck.rb DIST PROJECT|- PKG[:COMP] FLAG...' unless dist && project && spec && !flags.empty?
pkg, comp = spec.split(':', 2)
comp ||= 'lib'
dist = File.expand_path(dist)
root = project == '-' ? dist : File.join(dist, 'projects', project)
plan = JSON.parse(File.read(File.join(root, 'cache', 'plan.json')))
db = Dir.glob(File.join(root, 'packagedb', 'ghc-*')).first or abort 'no packagedb'
# a component is its own unit, or one entry of a per-package unit's
# `components` (a package with a custom setup)
unit = plan['install-plan'].find do |u|
  u['pkg-name'] == pkg && u['type'] == 'configured' &&
    (u['component-name'] == comp || (u['components'] || {}).key?(comp))
end
abort "no configured #{comp} for #{pkg} in #{root}" unless unit
depends = unit['components'] ? unit['components'][comp]['depends'] : unit['depends']
cname = comp == 'lib' ? nil : comp.split(':', 2)[1]
src = unit['pkg-src']['path']
distdir = unit['dist-dir']
cabal = Dir.glob(File.join(src, '*.cabal')).first or abort "no cabal file in #{src}"

# ---- the stanza's fields, conditionals included ---------------------------
lines = File.read(cabal).lines.map(&:chomp)
stanza = case comp
         when 'lib' then /\Alibrary\s*\z/i
         when /\Alib:(.*)\z/ then /\Alibrary\s+#{Regexp.escape(Regexp.last_match(1))}\s*\z/i
         when /\Atest:(.*)\z/ then /\Atest-suite\s+#{Regexp.escape(Regexp.last_match(1))}\s*\z/i
         when /\Aexe:(.*)\z/ then /\Aexecutable\s+#{Regexp.escape(Regexp.last_match(1))}\s*\z/i
         when /\Abench:(.*)\z/ then /\Abenchmark\s+#{Regexp.escape(Regexp.last_match(1))}\s*\z/i
         else abort "component #{comp}: lib, lib:NAME, test:NAME, exe:NAME or bench:NAME"
         end
start = lines.index { |l| l =~ stanza }
stop = lines.size
if start
  stop = ((start + 1)...lines.size).find { |i| lines[i] =~ /\A[A-Za-z]/ && lines[i] !~ /\A[A-Za-z-]+\s*:/ } || lines.size
elsif comp != 'lib'
  abort "no #{comp} stanza in #{cabal}"
else
  start = -1
  stop = lines.index { |l| l =~ /\A(library|executable|test-suite|benchmark|flag|source-repository|common)\b/i } || lines.size
end
compiler_version = plan['compiler-id'].to_s[/\Aghc-([0-9.]+)/, 1].to_s.split('.').map(&:to_i)
cond_atom = lambda do |e|
  v = case e
      when /\Aos\s*\(\s*([A-Za-z0-9_-]+)\s*\)\z/i then Regexp.last_match(1).downcase == 'linux'
      when /\Aarch\s*\(\s*([A-Za-z0-9_-]+)\s*\)\z/i then Regexp.last_match(1).downcase == 'x86_64'
      when /\Aflag\s*\(\s*([A-Za-z0-9_-]+)\s*\)\z/i then (unit['flags'] || {})[Regexp.last_match(1).downcase]
      when /\Aimpl\s*\(\s*ghc\s*(==|>=|<=|>|<|\^>=)\s*([0-9.]+)\s*\)\z/i
        op = Regexp.last_match(1)
        want = Regexp.last_match(2).split('.').map(&:to_i)
        c = compiler_version <=> want
        case op
        when '==' then compiler_version.first(want.size) == want
        when '>=' then c >= 0
        when '>' then c > 0
        when '<=' then c <= 0
        when '<' then c < 0
        else c >= 0 && (compiler_version <=> [want[0], want[1].to_i + 1]) < 0
        end
      end
  v
end
# A cabal condition: the atoms above, `true`, `false`, `!`, `&&`, `||` and
# parentheses, in three-valued logic; nil (an atom this cannot decide) is
# taken as true by the caller, as a bare unknown condition was.
holds_here = lambda do |expr|
  toks = expr.scan(/\|\||&&|!|\(|\)|[A-Za-z]+\s*\([^()]*\)|true|false/i)
  pos = 0
  parse_or = nil
  parse_atom = lambda do
    tok = toks[pos]
    pos += 1
    case tok
    when '('
      v = parse_or.call
      pos += 1 # the closing parenthesis
      v
    when /\Atrue\z/i then true
    when /\Afalse\z/i then false
    when nil then nil
    else cond_atom.call(tok)
    end
  end
  parse_not = lambda do
    if toks[pos] == '!'
      pos += 1
      v = parse_not.call
      v.nil? ? nil : !v
    else
      parse_atom.call
    end
  end
  parse_and = lambda do
    v = parse_not.call
    while toks[pos] == '&&'
      pos += 1
      w = parse_not.call
      v = if v == false || w == false then false elsif v.nil? || w.nil? then nil else true end
    end
    v
  end
  parse_or = lambda do
    v = parse_and.call
    while toks[pos] == '||'
      pos += 1
      w = parse_and.call
      v = if v == true || w == true then true elsif v.nil? || w.nil? then nil else false end
    end
    v
  end
  parse_or.call
end
# the stanza's lines, with the `common` stanzas it imports before them
# (purescript's `common defaults` carries its default-extensions)
seg = lines[(start + 1)...stop]
seg.grep(/\A\s*import\s*:\s*(.+)\z/i) { Regexp.last_match(1) }.flat_map { |v| v.split(',').map(&:strip) }.reverse_each do |name|
  ci = lines.index { |l| l =~ /\Acommon\s+#{Regexp.escape(name)}\s*\z/i } or abort "no common stanza #{name} in #{cabal}"
  cstop = ((ci + 1)...lines.size).find { |k| lines[k] =~ /\A[A-Za-z]/ && lines[k] !~ /\A[A-Za-z-]+\s*:/ } || lines.size
  seg = lines[(ci + 1)...cstop] + seg
end
fields = Hash.new { |h, k| h[k] = [] }
i = 0
n = seg.size
while i < n
  l = seg[i]
  # a condition on the os, the arch or the compiler version that does not
  # hold here: skip its block (an else block after it is then read like
  # any other lines); any other condition is taken as true
  if (c = l.match(/\A(\s*)if\s+(.+?)\s*\z/)) && holds_here.call(c[2]) == false
    ind = c[1].size
    j = i + 1
    j += 1 while j < n && (seg[j].strip.empty? || seg[j][/\A\s*/].size > ind)
    i = j
    next
  end
  if (m = l.match(/\A\s*([A-Za-z-]+)\s*:(.*)\z/)) && l !~ /\A\s*(if|else)\b/
    name = m[1].downcase
    # a comment ends its own line only: cabal-install lists its modules
    # after one
    val = +m[2].sub(/--.*\z/, '')
    ind = l[/\A\s*/].size
    j = i + 1
    while j < n && (seg[j].strip.empty? || seg[j][/\A\s*/].size > ind) && seg[j] !~ /\A\s*(if|else)\b/
      val << ' ' << seg[j].sub(/--.*\z/, '').strip
      j += 1
    end
    fields[name] << val.strip
    i = j
  else
    i += 1
  end
end
words = ->(k) { fields[k].flat_map { |v| v.split(/[\s,]+/) }.map { |w| w.delete('"') }.reject(&:empty?) }
srcdirs = words.call('hs-source-dirs')
srcdirs = ['.'] if srcdirs.empty?
exts = (words.call('default-extensions') + words.call('extensions')).map { |e| "-X#{e}" }
# Cabal compiles a component without a default-language as Haskell98
# (fromMaybe Haskell98 in Distribution.Simple.GHC.Internal); the compiler's
# own default is GHC2024, whose MonoLocalBinds would be wrong here
lang = words.call('default-language').first || 'Haskell98'
exts << "-X#{lang}"
exts += words.call('ghc-options').select { |o| o.start_with?('-X') }
cpp = words.call('cpp-options').map { |o| "-optP#{o}" }
incs = words.call('include-dirs').map { |d| "-I#{File.join(src, d)}" }
mods = (words.call('exposed-modules') + words.call('other-modules')).uniq
build = if cname.nil? then File.join(distdir, 'build')
        elsif comp.start_with?('lib:') then File.join(distdir, 'build', cname)
        else File.join(distdir, 'build', cname, "#{cname}-tmp")
        end
autogen = cname ? File.join(distdir, 'build', cname, 'autogen') : File.join(build, 'autogen')
main_is = words.call('main-is').first
main_file = main_is && srcdirs.map { |d| File.join(src, d, main_is) }.find { |p| File.file?(p) }
present = mods.select do |m|
  rel = m.tr('.', '/')
  srcdirs.any? { |d| %w[hs lhs hsc].any? { |e| File.file?(File.join(src, d, "#{rel}.#{e}")) } } ||
    File.file?(File.join(build, "#{rel}.hs")) || File.file?(File.join(autogen, "#{rel}.hs"))
end
deps = depends.flat_map { |d| ['-package-id', d] }
odir = File.join(R, '_build-work', 'typecheck', "#{project}-#{spec.tr(':', '-')}")
FileUtils.mkdir_p(odir)

# ---- mirrors of the modules whose pragma would override the flags --------
names = flags.map { |fl| Regexp.escape(fl.sub(/\A-(?:W|f)(?:no-|error=|warn=|no-error=|warn-|no-warn-)?/, '')) }
hide = /\s*(?:-w(?=\s|#|$)|-(?:W(?:no-|error=|warn=|no-error=)?|f(?:no-)?warn-)(?:#{names.join('|')})(?=\s|#|$))/
mirror = File.join(odir, 'mirror')
abort "refusing to clear #{mirror}" unless mirror.start_with?(File.join(R, '_build-work', 'typecheck') + '/')
FileUtils.rm_rf(mirror)
mirrored = []
present.each do |m|
  rel = m.tr('.', '/')
  file = (srcdirs.flat_map { |d| %w[hs lhs].map { |e| File.join(src, d, "#{rel}.#{e}") } } +
          [File.join(build, "#{rel}.hs"), File.join(autogen, "#{rel}.hs")]).find { |p| File.file?(p) }
  next unless file
  lines = File.read(file, encoding: 'UTF-8', invalid: :replace, undef: :replace).lines
  next unless lines.any? { |l| l =~ /OPTIONS/ && l =~ hide }
  copy = File.join(mirror, "#{rel}#{File.extname(file)}")
  FileUtils.mkdir_p(File.dirname(copy))
  File.write(copy, lines.map { |l| l =~ /OPTIONS/ ? l.gsub(hide, '') : l }.join)
  mirrored << m
end
macros = File.join(autogen, 'cabal_macros.h')
# cabal-install's own libraries, which the corpus uses as installed packages
# (lib/dist.rb, Dist.cabal_install_db), below the dist's store
cabal_install_db = File.join(File.dirname(File.dirname(GHC)), 'lib', 'cabal-install.conf.d')
argv = ['--make', '-fno-code', '-fforce-recomp', '-fkeep-going', '-hide-all-packages',
        *(File.directory?(cabal_install_db) ? ['-package-db', cabal_install_db] : []), '-package-db', db, *deps,
        # a bare -i drops GHC's default `.`, as cabal does: the wrappers of
        # libtests hold the library's own sources beside the tests
        '-i', *(ENV['TYPECHECK_GENERATED'] ? ["-i#{File.expand_path(ENV['TYPECHECK_GENERATED'])}"] : []), "-i#{mirror}", *srcdirs.map { |d| "-i#{File.join(src, d)}" }, "-i#{build}", "-i#{autogen}",
        *(File.file?(macros) ? ['-optP-include', "-optP#{macros}"] : []), "-I#{autogen}", "-I#{build}", *incs,
        *exts, *cpp, '-w', *flags, '-outputdir', odir, *present, *(main_file ? [main_file] : [])]
# the build tools of the component (a preprocessor such as hspec-discover)
# are executables the plan built: put their directories on the PATH
exe_deps = unit["components"] ? unit["components"][comp]["exe-depends"] : unit["exe-depends"]
bins = plan["install-plan"].select { |u| u["bin-file"] && (exe_deps || []).include?(u["id"]) }.map { |u| File.dirname(u["bin-file"]) }.uniq
env = bins.empty? ? {} : { "PATH" => (bins + [ENV["PATH"]]).join(":") }
o, s = Open3.capture2e(env, GHC, *argv, chdir: src)
File.write(File.join(odir, 'output.txt'), o)
puts "#{spec} (#{project}): #{present.size} modules (#{mods.size - present.size} without a source, #{mirrored.size} mirrored), status #{s.exitstatus}"
o.lines.each_with_index do |l, k|
  next unless l =~ /: (warning|error): /
  puts l.strip
  puts o.lines[k + 1].to_s.rstrip
end
