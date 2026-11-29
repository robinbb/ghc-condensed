#!/usr/bin/env ruby
# frozen_string_literal: true

# The hazard scan for making RebindableSyntax always on: where do the names
# the syntax would then resolve through the scope come from something other
# than the Prelude's entity?
#
#   ruby prelude-imports/rebindable-scan.rb [--build-root DIR] [--corpus]
#       [-o FILE] DIR...
#
# For every Haskell source under the directories (and, with --corpus, every
# manifest path and standalone-project copy of the external package corpus)
# it reports, as tab-separated lines (package, file, line, name, kind,
# detail, extensions):
#
#   definition     a top-level binding or signature of the name
#   class-method   a method of that name declared in a class
#   fixity         a fixity declaration of the name (so a binding is near)
#   import-list    an unqualified import naming it in an import list, from a
#                  module whose entity is not the Prelude's
#   import-all     an unqualified import of a whole module that exports
#                  such an entity (hiding lists respected)
#
# The extensions column names the ones that put a name in play
# (OverloadedStrings for fromString, OverloadedLists for fromList, fromListN
# and toList, OverloadedLabels for fromLabel, OverloadedRecordDot and
# OverloadedRecordUpdate for getField and setField, MonadComprehensions for
# mzip) when the module's pragmas enable them, and RebindableSyntax when it
# is already on, in which case the module's definitions are deliberate.
#
# Entities are told apart by original name: the exports of every module in
# the build root's package database come from `ghc --show-iface`, and the
# scanned sources contribute the names they define and export. An import of
# `>>=` from Control.Monad is the Prelude's `>>=` and is not reported.
#
# The names: the ones GHC.Rename.Expr, GHC.Rename.Pat and GHC.Rename.Env
# resolve with lookupSyntax* or lookupIfThenElse in this tree (>>=, >>,
# fail, fromInteger, fromRational, negate, ifThenElse, fromString,
# fromListN, fromList, toList, fromLabel, getField, setField, ==, mzip),
# plus those the plan lists that this compiler no longer rebinds
# (enumFrom, enumFromThen, enumFromTo, enumFromThenTo: arithmetic
# sequences are not rebindable; mfix: recursive do is gone), kept for
# the record and marked `not-consulted`.

require 'optparse'
require 'json'
require 'open3'
require 'set'
require 'yaml'
require_relative 'lib/source'
require_relative 'lib/cabal'

ROOT = File.expand_path('..', __dir__)

CONSULTED = {
  '>>=' => 'GHC.Internal.Base', '>>' => 'GHC.Internal.Base',
  'fail' => 'GHC.Internal.Control.Monad.Fail',
  'fromInteger' => 'GHC.Internal.Num', 'negate' => 'GHC.Internal.Num',
  'fromRational' => 'GHC.Internal.Real',
  'ifThenElse' => nil,
  'fromString' => 'GHC.Internal.Data.String',
  'fromListN' => 'GHC.Internal.IsList', 'fromList' => 'GHC.Internal.IsList',
  'toList' => 'GHC.Internal.IsList',
  'fromLabel' => 'GHC.Internal.OverloadedLabels',
  'getField' => 'GHC.Internal.Records', 'setField' => nil,
  '==' => 'GHC.Internal.Classes',
  'mzip' => 'GHC.Internal.Control.Monad.Zip'
}.freeze
NOT_CONSULTED = {
  'enumFrom' => 'GHC.Internal.Enum', 'enumFromThen' => 'GHC.Internal.Enum',
  'enumFromTo' => 'GHC.Internal.Enum', 'enumFromThenTo' => 'GHC.Internal.Enum',
  'mfix' => 'GHC.Internal.Control.Monad.Fix'
}.freeze
NAMES = CONSULTED.merge(NOT_CONSULTED).freeze
GATED = {
  'fromString' => 'OverloadedStrings', 'fromListN' => 'OverloadedLists',
  'fromList' => 'OverloadedLists', 'toList' => 'OverloadedLists',
  'fromLabel' => 'OverloadedLabels', 'getField' => 'OverloadedRecordDot',
  'setField' => 'OverloadedRecordUpdate', 'mzip' => 'MonadComprehensions'
}.freeze
EXTS = %w[RebindableSyntax OverloadedStrings OverloadedLists OverloadedLabels
          OverloadedRecordDot OverloadedRecordUpdate MonadComprehensions].freeze

opts = { build_root: '_build-lateccs', corpus: false, out: nil }
OptionParser.new do |o|
  o.on('--build-root DIR') { |v| opts[:build_root] = v }
  o.on('--corpus', 'Scan the manifest paths of external-packages too') { opts[:corpus] = true }
  o.on('-o FILE') { |v| opts[:out] = v }
end.parse!

dirs = ARGV.dup
packages = {} # path prefix -> package name
if opts[:corpus]
  m = YAML.load_file(File.join(ROOT, 'external-packages', 'manifest.yaml'))
  m['packages'].each do |e|
    d = File.join(ROOT, 'external-packages', e['path'])
    next unless Dir.exist?(d)

    dirs << d
    packages[d] = e['name']
  end
  Dir.glob(File.join(ROOT, 'external-packages', 'projects', '*', 'vendored', '*')).each do |d|
    next unless File.directory?(d)

    dirs << d
    packages[d] = "#{d.split('/')[-3]}/#{File.basename(d)}"
  end
end
abort 'rebindable-scan.rb: no directories' if dirs.empty?

def rel(path)
  File.expand_path(path).delete_prefix(ROOT + '/')
end

# ---- exports of the installed packages ----------------------------------

def occ(orig)
  orig.match(/\A((?:[A-Z][\w']*\.)*)(.+)\z/)[2]
end

def orig_module(orig)
  m = orig.match(/\A((?:[A-Z][\w']*\.)*)(.+)\z/)
  m[1].chomp('.')
end

# module name -> { occ -> original module } for the rebindable names
def installed_exports(build_root)
  ghc = File.join(ROOT, build_root, 'stage1', 'bin', 'ghc')
  lib = Dir.glob(File.join(ROOT, build_root, 'stage1', 'lib', 'x86_64-linux-ghc-*')).first
  abort "rebindable-scan.rb: no stage 1 library directory under #{build_root}" unless lib

  cache = File.join(__dir__, 'measurements', 'exports-cache.json')
  return JSON.parse(File.read(cache)) if File.exist?(cache)

  result = {}
  his = Dir.glob(File.join(lib, '*', '**', '*.hi'))
  queue = Queue.new
  his.each { |h| queue << h }
  mutex = Mutex.new
  threads = 8.times.map do
    Thread.new do
      while (h = queue.pop(true) rescue nil)
        out, _err, st = Open3.capture3(ghc, '--show-iface', h)
        next unless st.success?

        lines = out.lines.map(&:chomp)
        i = lines.index('exports:')
        next unless i

        modname = h.delete_prefix(lib + '/').split('/', 2)[1].sub(/\.hi\z/, '').tr('/', '.')
        found = {}
        lines[(i + 1)..].each do |l|
          break unless l.start_with?('  ')

          entry = l.strip
          names = if (mm = entry.match(/\A(\S+?)(\|)?\{(.*)\}\z/))
                    (mm[2] ? [] : [mm[1]]) + mm[3].split
                  else
                    [entry]
                  end
          names.each do |n|
            o = occ(n)
            next unless NAMES.key?(o)

            found[o] = n.include?('.') && n != o ? orig_module(n) : modname
          end
        end
        mutex.synchronize { result[modname] = found unless found.empty? }
      end
    end
  end
  threads.each(&:join)
  FileUtils.mkdir_p(File.dirname(cache))
  File.write(cache, JSON.pretty_generate(result))
  result
end

require 'fileutils'
exports = installed_exports(opts[:build_root])
$stderr.puts "rebindable-scan.rb: #{exports.size} installed modules export a rebindable name"

# ---- source scan ----------------------------------------------------------

IDENT = /[a-z_][\w']*/
OP = %r{[!#$%&*+./<=>?@\\^|~:-]+}
KEYWORDS = /\A(import|module|data|type|newtype|class|instance|infix[lr]?|deriving|foreign|default|pattern|where|let|in)\b/

def pkg_of(path, packages, cabals)
  packages.each { |d, n| return n if File.expand_path(path).start_with?(d + '/') }
  dir = File.dirname(path)
  cabals[dir] ||= begin
    c = PreludeImports::Cabal.nearest(dir, ROOT)
    c ? (PreludeImports::Cabal.new(c).name || File.basename(c, '.cabal')) : rel(path).split('/').first(2).join('/')
  end
end

def name_token?(tok, name)
  tok == name || tok == "(#{name})"
end

# Finds the rebindable names a module defines at top level or declares as
# class methods, and whether it exports them.
Finding = Struct.new(:file, :line, :name, :kind, :detail)

def scan_definitions(src)
  findings = []
  stripped = src.stripped[0]
  lines = stripped.lines
  in_class = false
  lines.each_with_index do |l, i|
    next if l.strip.empty?

    col0 = !l.match?(/\A[ \t]/)
    if col0
      in_class = l.start_with?('class ')
      next if l.match?(KEYWORDS) && !l.start_with?('infix')

      if (m = l.match(/\Ainfix[lr]?\s+\d\s+(.*)/))
        m[1].split(',').map(&:strip).each do |o|
          o = o.delete('`')
          findings << Finding.new(src.path, i + 1, o, 'fixity', nil) if NAMES.key?(o)
        end
        next
      end
      toks = l.split(/\s+/)
      first = toks[0]
      # `(>>=) ...`, `name ...`: a signature or clause of the first token;
      # `x >>= y = ...`: an infix clause of the second.
      NAMES.each_key do |n|
        if name_token?(first, n) || (first.start_with?('(') && first.match?(/\A\(\s*#{Regexp.escape(n)}\s*\)/))
          findings << Finding.new(src.path, i + 1, n, 'definition', l.strip[0, 60])
        elsif toks[1] && toks[1] == n && l.match?(/\A#{IDENT}\s+#{Regexp.escape(n)}\s/) && n.match?(OP)
          findings << Finding.new(src.path, i + 1, n, 'definition', l.strip[0, 60])
        elsif toks[1] && toks[1] == "`#{n}`"
          findings << Finding.new(src.path, i + 1, n, 'definition', l.strip[0, 60])
        end
      end
      # several names in one signature: `(>>=), (>>) :: ...`
      if l.match?(/\A[(\w].*::/) && l.include?(',')
        l.split('::').first.split(',').map(&:strip).each do |t|
          t = t.delete('()').strip
          findings << Finding.new(src.path, i + 1, t, 'definition', l.strip[0, 60]) if NAMES.key?(t) && t != first.delete('()')
        end
      end
    elsif in_class
      head = l.split('::').first
      next unless l.include?('::') || l.match?(/\A\s+(\(#{OP}\)|#{IDENT})\s*=/)

      head.split(',').map(&:strip).each do |t|
        t = t.delete('()').strip
        findings << Finding.new(src.path, i + 1, t, 'class-method', l.strip[0, 60]) if NAMES.key?(t)
      end
    end
  end
  findings.uniq { |f| [f.line, f.name, f.kind] }
end

# What a module exports of the names it defines: everything with no export
# list, else the names listed (as plain items; a class listed with (..) is
# taken to export its methods).
def exported(src, defined)
  h = src.header
  return defined if h.nil? || h.export_text.nil?

  text = h.export_text
  defined.select do |n|
    text.match?(/(?<![\w'])#{Regexp.escape(n)}(?![\w'])/) || (n.match?(OP) && text.include?("(#{n})")) ||
      text.match?(/\(\s*\.\.\s*\)/) || text.match?(/(?<![\w'.])module\s+[A-Z]/)
  end
end

findings = []
source_exports = {} # module -> { name -> module }
files = []
dirs.each do |d|
  Dir.glob(File.join(d, '**', '*'), File::FNM_DOTMATCH).each do |f|
    next unless File.file?(f) && !File.symlink?(f) && PreludeImports::Source.kind_of(f)
    next if f.split('/').any? { |c| %w[dist dist-newstyle .git _build _build-lateccs _build-verify].include?(c) }

    files << f
  end
end
files.uniq!
files.sort!
$stderr.puts "rebindable-scan.rb: #{files.size} sources"

cabals = {}
parsed = {}
pkg_dirs = Hash.new do |h, d|
  c = PreludeImports::Cabal.nearest(d, ROOT)
  h[d] = c ? File.dirname(c) : nil
end
files.each do |f|
  begin
    src = PreludeImports::Source.new(f)
  rescue StandardError
    next
  end
  parsed[f] = src
  defs = scan_definitions(src)
  findings.concat(defs)
  names = defs.select { |x| %w[definition class-method].include?(x.kind) }.map(&:name).uniq
  next if names.empty?

  exp = exported(src, names)
  next if exp.empty?

  # Keyed by module name and by the directory that holds the module, since
  # the testsuite has many unrelated modules of the same name.
  (source_exports[src.module_name] ||= []) << [File.dirname(File.expand_path(f)), exp.to_h { |n| [n, src.module_name] }]
end

# The exports of a source module as seen from an importing file: the copy
# in the same package (the nearest .cabal file's directory) or directory.
def source_table(source_exports, mod, importer, cabals)
  entries = source_exports[mod]
  return {} unless entries

  dir = File.dirname(File.expand_path(importer))
  pkg = cabals[dir]
  entries.select { |d, _| d == dir || (pkg && d.start_with?(pkg + '/')) }.map(&:last).reduce({}, :merge)
end

# `==` from Data.Type.Equality is a type family, in the type namespace, which
# a literal pattern never consults.
TYPE_LEVEL = { '==' => %w[GHC.Internal.Data.Type.Equality] }.freeze

# Imports: every unqualified import whose module exports a differing entity.
IMPORT = /^[ \t]*import\s+(?:(?:qualified|safe)\s+)*(?:"[^"]*"\s+)?(qualified\s+)?([A-Z][\w'.]*)(?![\w'.])([^\n]*)/
parsed.each do |f, src|
  stripped = src.stripped[0]
  stripped.scan(IMPORT) do
    m = Regexp.last_match
    next if m[1]

    mod = m[2]
    rest = m[3]
    line = stripped[0...m.begin(0)].count("\n") + 1
    next if rest.match?(/\A\s*(qualified|as)\b/) && !rest.match?(/\A\s*as\s+[A-Z][\w'.]*\s*(\(|hiding|$)/)

    table = (exports[mod] || {}).merge(source_table(source_exports, mod, f, pkg_dirs))
    table = table.reject { |name, orig| (TYPE_LEVEL[name] || []).include?(orig) }
    next if table.empty?

    # the import list or hiding list, which may run on for several lines
    list = nil
    hiding = false
    if (k = stripped.index(/\S/, m.end(2))) && stripped[k..].match?(/\A(as\s+[A-Z][\w'.]*\s*)?(hiding\s*)?\(/)
      hiding = stripped[k..].match?(/\A(as\s+[A-Z][\w'.]*\s*)?hiding/)
      open = stripped.index('(', k)
      close = PreludeImports::Haskell.matching_paren(stripped, open)
      list = close ? stripped[(open + 1)...close] : ''
    end
    table.each do |name, orig|
      canon = NAMES[name]
      next if canon && orig == canon

      mentioned = list && (list.match?(/(?<![\w'])#{Regexp.escape(name)}(?![\w'])/) || list.include?("(#{name})"))
      if list.nil? || hiding
        next if hiding && mentioned

        findings << Finding.new(f, line, name, 'import-all', "#{mod} (#{orig})")
      elsif mentioned
        findings << Finding.new(f, line, name, 'import-list', "#{mod} (#{orig})")
      end
    end
  end
end

# ---- output ---------------------------------------------------------------

def exts_of(src)
  flags = []
  src.pragmas.each do |p|
    next unless p.match?(/\A\{-#\s*(LANGUAGE|OPTIONS_GHC)/i)

    EXTS.each { |e| flags << e if p.match?(/(?<![\w'])(-X)?#{e}(?![\w'])/) }
  end
  flags.uniq
end

rows = findings.map do |x|
  src = parsed[x.file]
  exts = src ? exts_of(src) : []
  gate = GATED[x.name]
  tags = exts.dup
  tags << 'not-consulted' if NOT_CONSULTED.key?(x.name)
  tags << "needs-#{gate}" if gate && !exts.include?(gate)
  [pkg_of(x.file, packages, cabals), rel(x.file), x.line, x.name, x.kind, x.detail.to_s, tags.join(',')]
end
rows.uniq!
rows.sort_by! { |r| [r[0], r[1], r[2].to_i, r[3]] }
out = ["package\tfile\tline\tname\tkind\tdetail\textensions"] + rows.map { |r| r.join("\t") }
if opts[:out]
  File.write(opts[:out], out.join("\n") + "\n")
  $stderr.puts "rebindable-scan.rb: #{rows.size} findings written to #{opts[:out]}"
else
  puts out
end
summary = Hash.new(0)
rows.each { |r| summary[[r[4], r[3]]] += 1 }
$stderr.puts 'by kind and name:'
summary.sort_by { |k, v| [k[0], -v, k[1]] }.each { |(kind, name), v| $stderr.printf("  %-13s %-15s %5d\n", kind, name, v) }
