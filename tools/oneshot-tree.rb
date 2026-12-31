#!/usr/bin/env ruby
# frozen_string_literal: true

# Typecheck changed modules of the packages Hadrian builds, one at a time,
# without a build: each under its package's extensions, include directories
# and dependencies (from the cabal file and the inplace registration),
# against the interfaces of the built root, so that a failing module hides
# no other. An .hsc file goes through hsc2hs first. A module without an
# interface in the root is listed as unbuilt (tests, Windows).
#
#   ruby tools/oneshot-tree.rb [--root _build] [--stage stage1] [--ghc GHC] [--jobs N] OUT [FILE...]
#
# With `--stage stage0` and the bootstrap compiler as GHC it checks the
# modules stage 0 compiles, whose Prelude differs.
#
# FILE defaults to what git reports as modified. OUT gets the compiler's
# output, whose paths are relative to the repository.
require 'etc'
require 'fileutils'
require 'open3'
require 'optparse'

R = File.expand_path('..', __dir__)
root = '_build'
jobs = [Etc.nprocessors - 4, 1].max
stage_name = 'stage1'
ghc = nil
extra = []
OptionParser.new do |o|
  o.on('--root D') { |d| root = d }
  o.on('--jobs N', Integer) { |n| jobs = n }
  o.on('--stage S') { |v| stage_name = v }
  o.on('--ghc G') { |g| ghc = g }
  o.on('--arg A') { |a| extra << a }
end.parse!(ARGV)
Dir.chdir(R)
out = ARGV.shift or abort 'oneshot-tree.rb OUT [FILE...]'
files = ARGV.empty? ? `git diff --name-only`.split("\n") : ARGV
files = files.grep(/\A(libraries|utils|ghc|linters)\/.*\.(hs|hsc|lhs|hs-boot)\z/)
stage = "#{root}/#{stage_name}"
GHC = ghc || File.expand_path("#{root}/stage1/bin/ghc")
HSC = File.expand_path("#{root}/stage1/bin/hsc2hs")
tmp = File.expand_path("#{File.dirname(out)}/oneshot-tmp")
FileUtils.mkdir_p(tmp)


Pkg = Struct.new(:build, :srcdirs, :args, keyword_init: true)
packages = {}
package = lambda do |dir|
  packages[dir] ||= begin
    cabal = Dir.glob("#{dir}/*.cabal").first
    text = File.read(cabal).lines.map { |l| l.sub(/^\s*--.*$/, '') }.join
    text = text.split(/^(?=(?:test-suite|benchmark)\b)/i).reject { |p| p.match?(/\A(test-suite|benchmark)\b/i) }.join
    field = lambda do |n|
      text.scan(/^([ \t]*)#{n}\s*:(.*(?:\n\1[ \t]+\S.*|\n[ \t]*$)*)/i).flat_map { |_, v| v.split(/[\s,]+/) }.map { |w| w.delete('"') }.reject(&:empty?).uniq
    end
    build = "#{stage}/#{dir}/build"
    reg = "#{stage}/#{dir}/inplace-pkg-config"
    t = File.file?(reg) ? File.read(reg) : ''
    conf = t[/^id:\s*(\S+)/, 1] && { id: t[/^id:\s*(\S+)/, 1], deps: t[/^depends:(.*?)(?=^\S|\z)/m, 1].to_s.split }
    unless conf
      # an executable has no registration: its dependencies are the package
      # blocks of cabal_macros.h, the first being itself
      m = Dir.glob(["#{build}/autogen/cabal_macros.h", "#{build}/*/autogen/cabal_macros.h"]).first.to_s
      self_id, *blocks = File.file?(m) ? File.read(m).scan(%r{^/\* package (\S+) \*/}).flatten : []
      conf = { id: self_id ? "#{self_id}-inplace" : 'main', deps: blocks.map { |b| "#{b}-inplace" } }
    end
    srcdirs = field.('hs-source-dirs')
    srcdirs |= ['.']
    incs = (["#{build}/autogen", "#{build}/include", "#{dir}/include"] + field.('include-dirs').flat_map { |d| ["#{dir}/#{d}", "#{build}/#{d}"] } +
            Dir.glob("#{stage}/rts/build/include") + Dir.glob("#{stage}/libraries/ghc-internal/build/include") + ['rts/include']).uniq.select { |d| File.directory?(d) }
    macros = Dir.glob(["#{build}/autogen/cabal_macros.h", "#{build}/*/autogen/cabal_macros.h"]).first.to_s
    args = ['-package-env', '-', '-hide-all-packages', '-no-user-package-db', "-package-db=#{stage}/inplace/package.conf.d", *["#{stage}/lib/cabal-install.conf.d"].select { |d| File.directory?(d) }.map { |d| "-package-db=#{d}" },
            *conf[:deps].flat_map { |d| ['-package-id', d] }, '-this-unit-id', conf[:id],
            "-X#{field.('default-language').first || 'Haskell98'}", *field.('default-extensions').map { |e| "-X#{e}" },
            *field.('ghc-options').grep(/\A-f(?!no-code)/), *field.('cpp-options').grep(/\A-[DU]/).map { |d| "-optP#{d}" }, *incs.map { |d| "-I#{d}" }]
    args += ['-optP-include', "-optP#{macros}"] if File.file?(macros)
    Pkg.new(build: build, srcdirs: srcdirs, args: args)
  end
end

unbuilt = []
tasks = files.filter_map do |f|
  dir = File.dirname(f)
  dir = File.dirname(dir) until dir == '.' || (!Dir.glob("#{dir}/*.cabal").empty? && Dir.exist?("#{stage}/#{dir}/build"))
  (unbuilt << f; next) if dir == '.'
  pkg = package.(dir)
  rel = f.delete_prefix("#{dir}/")
  mod = pkg.srcdirs.sort_by { |d| -d.size }.filter_map { |d| d == '.' ? rel : (rel.delete_prefix("#{d}/") if rel.start_with?("#{d}/")) }
           .find { |m| File.file?("#{pkg.build}/#{m.sub(/\.(hs|hsc|lhs|hs-boot)\z/, m.end_with?('-boot') ? '.hi-boot' : '.hi')}") }
  (unbuilt << f; next) unless mod
  [f, pkg]
end
File.write("#{out}.unbuilt", unbuilt.join("\n") + "\n")
queue = Queue.new
tasks.each { |t| queue << t }
results = {}
lock = Mutex.new
Array.new(jobs) do |j|
  Thread.new do
    while (f, pkg = (queue.pop(true) rescue nil))
      src = f
      text = +''
      if f.end_with?('.hsc')
        src = "#{tmp}/#{f.tr('/', '%')}".sub(/\.hsc\z/, '.hs')
        incs = pkg.args.select { |a| a.start_with?('-I') }
        o, st = Open3.capture2e(HSC, *incs, "--output=#{src}", f)
        text << o unless st.success?
      end
      o, st = Open3.capture2e(GHC, '-c', '-fno-code', *pkg.args, *extra, '-hidir', pkg.build, "-i#{pkg.build}", src)
      text << o.scrub
      lock.synchronize { results[f] = [st.success?, text] }
    end
  end
end.each(&:join)
File.write(out, results.sort.map { |f, (ok, t)| t.strip.empty? && ok ? '' : "=== #{f}\n#{t}\n" }.join)
bad = results.reject { |_, (ok, _)| ok }
puts "#{results.size} typechecked, #{bad.size} failed, #{unbuilt.size} unbuilt"
codes = results.values.map(&:last).join.scan(/error: (?:\[(GHC-\d+)\])?/).flatten.tally
codes.sort_by { |_, n| -n }.each { |c, n| puts "  #{n} #{c || 'without a code'}" }
