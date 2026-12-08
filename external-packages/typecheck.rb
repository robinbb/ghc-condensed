#!/usr/bin/env ruby
# frozen_string_literal: true
#
# Typecheck the library of a built corpus package against its dist, with
# -w and the given warning flags forced, to find the sites a pragma, a
# `-w` or a cabal ghc-options line hid from the build logs (what the
# strip then removes). The command is rebuilt from the plan (the
# dependencies, by unit id), the dist (cabal_macros.h, the generated
# modules) and the cabal file's library stanza (source dirs, extensions,
# cpp options, include dirs, modules); conditionals are taken as true and
# a listed module without a source is dropped. Every warning and error
# the compiler prints is listed with its first line of detail; under -w
# the warnings are those of the forced flags.
#
#   ruby external-packages/typecheck.rb DIST PROJECT|- PKG FLAG...
#
# DIST is a corpus dist, PROJECT one of its projects (libtests, cabal,
# purescript) or `-` for the main root, PKG the package name in that
# plan, and FLAG a warning flag to force (`-Wdodgy-exports`). The
# compiler is the dist's (the built stage 1). Run from the repository
# root; the output is kept under _build-work/typecheck/.
require 'json'
require 'open3'
require 'fileutils'

R = File.expand_path('..', __dir__)
GHC = File.join(R, '_build-lateccs/stage1/bin/ghc')
dist, project, pkg, *flags = ARGV
abort 'typecheck.rb DIST PROJECT|- PKG FLAG...' unless dist && project && pkg && !flags.empty?
dist = File.expand_path(dist)
root = project == '-' ? dist : File.join(dist, 'projects', project)
plan = JSON.parse(File.read(File.join(root, 'cache', 'plan.json')))
db = Dir.glob(File.join(root, 'packagedb', 'ghc-*')).first or abort 'no packagedb'
unit = plan['install-plan'].find { |u| u['pkg-name'] == pkg && u['component-name'] == 'lib' && u['type'] == 'configured' }
abort "no configured library for #{pkg} in #{root}" unless unit
src = unit['pkg-src']['path']
distdir = unit['dist-dir']
cabal = Dir.glob(File.join(src, '*.cabal')).first or abort "no cabal file in #{src}"

# ---- the library stanza's fields, conditionals included --------------------
lines = File.read(cabal).lines.map(&:chomp)
start = lines.index { |l| l =~ /\Alibrary\s*\z/i }
stop = lines.size
if start
  stop = ((start + 1)...lines.size).find { |i| lines[i] =~ /\A[A-Za-z]/ && lines[i] !~ /\A[A-Za-z-]+\s*:/ } || lines.size
else
  start = -1
  stop = lines.index { |l| l =~ /\A(library|executable|test-suite|benchmark|flag|source-repository|common)\b/i } || lines.size
end
fields = Hash.new { |h, k| h[k] = [] }
i = start + 1
while i < stop
  l = lines[i]
  if (m = l.match(/\A\s*([A-Za-z-]+)\s*:(.*)\z/)) && l !~ /\A\s*(if|else)\b/
    name = m[1].downcase
    val = +m[2]
    ind = l[/\A\s*/].size
    j = i + 1
    while j < stop && (lines[j].strip.empty? || lines[j][/\A\s*/].size > ind) && lines[j] !~ /\A\s*(if|else)\b/
      val << ' ' << lines[j].strip
      j += 1
    end
    fields[name] << val.gsub(/--.*\z/, '').strip
    i = j
  else
    i += 1
  end
end
words = ->(k) { fields[k].flat_map { |v| v.split(/[\s,]+/) }.reject(&:empty?) }
srcdirs = words.call('hs-source-dirs')
srcdirs = ['.'] if srcdirs.empty?
exts = (words.call('default-extensions') + words.call('extensions')).map { |e| "-X#{e}" }
lang = words.call('default-language').first
exts << "-X#{lang}" if lang
exts += words.call('ghc-options').select { |o| o.start_with?('-X') }
cpp = words.call('cpp-options').map { |o| "-optP#{o}" }
incs = words.call('include-dirs').map { |d| "-I#{File.join(src, d)}" }
mods = (words.call('exposed-modules') + words.call('other-modules')).uniq
build = File.join(distdir, 'build')
autogen = File.join(build, 'autogen')
present = mods.select do |m|
  rel = m.tr('.', '/')
  srcdirs.any? { |d| %w[hs lhs hsc].any? { |e| File.file?(File.join(src, d, "#{rel}.#{e}")) } } ||
    File.file?(File.join(build, "#{rel}.hs")) || File.file?(File.join(autogen, "#{rel}.hs"))
end
deps = unit['depends'].flat_map { |d| ['-package-id', d] }
odir = File.join(R, '_build-work', 'typecheck', "#{project}-#{pkg}")
FileUtils.mkdir_p(odir)
argv = ['--make', '-fno-code', '-fforce-recomp', '-hide-all-packages', '-package-db', db, *deps,
        *srcdirs.map { |d| "-i#{File.join(src, d)}" }, "-i#{build}", "-i#{autogen}",
        '-optP-include', "-optP#{File.join(autogen, 'cabal_macros.h')}", "-I#{autogen}", "-I#{build}", *incs,
        *exts, *cpp, '-w', *flags, '-outputdir', odir, *present]
o, s = Open3.capture2e(GHC, *argv, chdir: src)
File.write(File.join(odir, 'output.txt'), o)
puts "#{pkg} (#{project}): #{present.size} modules (#{mods.size - present.size} without a source), status #{s.exitstatus}"
o.lines.each_with_index do |l, k|
  next unless l =~ /: (warning|error): /
  puts l.strip
  puts o.lines[k + 1].to_s.rstrip
end
