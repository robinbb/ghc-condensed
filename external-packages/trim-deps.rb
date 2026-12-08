#!/usr/bin/env ruby
# frozen_string_literal: true

# Trims the build-depends a warning-mode corpus run reported unused:
# every GHC-42258 block of the given logs names its home unit, the
# dist's plan.json files map the unit to a component and a package
# directory, and the component's stanza loses the entries no module
# imports. Three kinds of dependency the check cannot see are resolved
# first, so that nothing is left to a warning: a dependency the
# component's sources use only through its MIN_VERSION_/VERSION_ CPP
# macros has those conditionals resolved for the version the corpus
# pins (`#if MIN_VERSION_x(1,2,3)` becomes `#if 1` or `#if 0`) and is
# then trimmed; one that lives in a `common` stanza the component
# imports moves into the stanzas of the components that do import it,
# or goes when none does; one the library only re-exports modules of
# (`reexported-modules`) gets an `import M ()` of such a module in the
# library's first module, which the compiler never reports unused.
# Every `-Wwarn=unused-packages` in an edited cabal file is removed. A
# dependency not found at all, and a block whose unit is `main` (a
# custom Setup.hs, compiled with every package of setup-depends), are
# left for a hand edit. A wrapper package intree.rb generated is edited
# in the library's cabal file it was generated from (rerun intree.rb
# afterwards).
#
#   ruby external-packages/trim-deps.rb --dist DIST LOG... \
#       [--apply] [--json OUT]
#
# DIST is a corpus dist (its cache/plan.json and the
# projects/*/cache/plan.json give the units and the versions), or a
# directory holding copies of them; the logs are the dist's logs/
# directory or any of its files. Without --apply the actions are
# printed and nothing is written; --json records them for the manifest
# notes. Run from the repository root. A component's block appears
# once per cabal invocation that ran its dependency analysis, so the
# requests are collapsed; a comma inside a comment of a build-depends
# field does not split entries; an old cabal file keeps its library's
# fields in the header, which then counts as the library stanza.
require 'json'
require 'optparse'
require 'set'

R = File.expand_path('..', __dir__)
opts = { apply: false, json: nil, dist: nil }
OptionParser.new do |o|
  o.on('--dist DIR') { |d| opts[:dist] = d }
  o.on('--apply') { opts[:apply] = true }
  o.on('--json FILE') { |f| opts[:json] = f }
end.parse!(ARGV)
unless opts[:dist] && !ARGV.empty?
  abort 'trim-deps.rb --dist DIST LOG... [--apply] [--json OUT]'
end

# A parallel build interleaves jobs, so another job's output may prefix
# the header line or sit between a block's lines: the parts are found
# anywhere on a line, and a block ends at the first blank line after
# its first entry, or after 60 lines.
HEADER = /<no location info>: (?<sev>warning|error): \[GHC-42258\]/
UNIT = /but were not needed for compilation of \W(?<unit>[^\u2019'’]+)\W:/
ENTRY = /- (?<pkg>\S+) \(exposed by flag (?<flag>[^)]+)\)\s*\z/
OPT_OUT = '-Wwarn=unused-packages'

# The blocks of a log: [severity, unit, [[package, flag]], line].
def read_blocks(log)
  lines = File.readlines(log, chomp: true, encoding: 'UTF-8',
                              invalid: :replace, undef: :replace)
  found = []
  lines.each_with_index do |line, i|
    m = HEADER.match(line) or next
    unit = nil
    packages = []
    j = i + 1
    while j < lines.size && j <= i + 60
      l = lines[j]
      break if l.strip.empty? && packages.any?
      break if HEADER.match?(l)
      unit ||= UNIT.match(l)&.[](:unit)
      e = ENTRY.match(l)
      packages << [e[:pkg], e[:flag]] if e
      j += 1
    end
    found << [m[:sev], unit, packages, i + 1]
  end
  found
end

# ---- the plans -----------------------------------------------------------
Plan = Struct.new(:name, :by_id, :local_names)
plans = {}
versions = {} # package name -> version, from every plan
plan_files = Dir.glob([File.join(opts[:dist], 'cache', 'plan.json'),
                       File.join(opts[:dist], 'projects', '*', 'cache',
                                 'plan.json')])
plan_files.each do |f|
  name = f.include?('/projects/') ? f[%r{/projects/([^/]+)/}, 1] : 'main'
  units = JSON.parse(File.read(f))['install-plan']
  units.each { |u| versions[u['pkg-name']] ||= u['pkg-version'] }
  by_id = units.to_h { |u| [u['id'], u] }
  local = units.select { |u| u['style'] == 'local' }
               .map { |u| u['pkg-name'] }.to_set
  plans[name] = Plan.new(name, by_id, local)
end
abort 'no plan.json under the dist' if plans.empty?

def plan_for(plans, log)
  base = File.basename(log)
  return plans['main'] if base =~ /\Abuild-tier\d\.log\z/
  if (m = base.match(/\Abuild-(.+)\.log\z/)) && plans[m[1]]
    return plans[m[1]]
  end
  if (m = base.match(/\Atest-(.+?)(?:-\d+)?\.log\z/))
    cands = plans.values.select { |p| p.local_names.include?(m[1]) }
    return cands.find { |p| p.name == 'main' } || cands.first
  end
  nil
end

# ---- the blocks ----------------------------------------------------------
Block = Struct.new(:unit, :severity, :packages, :log, :line)
blocks = []
logs = ARGV.flat_map do |a|
  File.directory?(a) ? Dir.glob(File.join(a, '*.log')).sort : [a]
end
logs.each do |log|
  read_blocks(log).each do |sev, unit, packages, line|
    blocks << Block.new(unit, sev, packages, log, line)
  end
end

# ---- cabal file surgery --------------------------------------------------
STANZA = /\A(library|executable|test-suite|benchmark|common|flag|
            source-repository|custom-setup|foreign-library)\b/ix

# The stanzas of a cabal file: name (nil for the main library), kind,
# the range of line indices, the common stanzas it imports.
def stanzas(lines)
  out = []
  lines.each_with_index do |l, i|
    next unless l.match?(/\A[^\s-]/)
    out.last[:to] = i - 1 if out.any?
    m = l.match(STANZA)
    kind = m ? m[1].downcase : nil
    name = l.sub(/\s*--.*\z/, '').split[1]
    out << { kind: kind, name: name, from: i, to: lines.size - 1,
             header: l }
  end
  out.last[:to] = lines.size - 1 if out.any?
  out.each do |s|
    s[:imports] = lines[s[:from]..s[:to]].flat_map do |l|
      next [] unless l.match?(/\A\s+import\s*:/i)
      l.sub(/\A\s+import\s*:/i, '').sub(/--.*/, '').split(',')
       .map(&:strip).reject(&:empty?)
    end
  end
  out
end

def find_stanza(sts, kind, name)
  sts.find do |s|
    s[:kind] == kind && (name.nil? ? s[:name].nil? : s[:name] == name)
  end
end

COMPONENT_KINDS = %w[library executable test-suite benchmark].freeze

# An old cabal file keeps its library's fields in the header, before any
# stanza; that header is then the library stanza.
def library_stanza(sts, lines)
  find_stanza(sts, 'library', nil) || begin
    first = sts.find { |s| s[:kind] }
    to = first ? first[:from] - 1 : lines.size - 1
    header_fields = lines[0..to].any? do |l|
      l.match?(/\A(exposed-modules|build-depends)\s*:/i)
    end
    if header_fields
      { kind: 'library', name: nil, from: 0, to: to, header: '',
        imports: [] }
    end
  end
end

def indent_of(l) = l[/\A[ \t]*/].size

# The fields named name in a line range: [header index, last index]. A
# continuation line is indented more than the field; a blank line
# continues the field when the next non-blank line does.
def fields(lines, from, to, name)
  found = []
  i = from
  while i <= to
    l = lines[i]
    if l.match?(/\A[ \t]*#{name}[ \t]*:/i)
      ind = indent_of(l)
      j = i + 1
      j += 1 while j <= to && continues?(lines, j, to, ind)
      found << [i, j - 1]
      i = j
    else
      i += 1
    end
  end
  found
end

def dep_fields(lines, from, to) = fields(lines, from, to, 'build-depends')

def continues?(lines, j, to, ind)
  if lines[j].strip.empty?
    k = (j + 1..to).find { |x| !lines[x].strip.empty? }
    k && indent_of(lines[k]) > ind
  else
    indent_of(lines[j]) > ind
  end
end

# The value of a field (its text after the colon, continuation lines
# joined), or nil.
def field_values(lines, from, to, name)
  fields(lines, from, to, name).map do |hi, lo|
    lines[hi..lo].join("\n").sub(/\A[ \t]*#{name}[ \t]*:/i, '')
  end
end

def field_value(lines, from, to, name)
  field_values(lines, from, to, name).first
end

# Split a body on the commas outside braces and outside comments,
# keeping the text of each segment.
def segments(body)
  segs = []
  cur = +''
  depth = 0
  line = +''      # the current line so far, to spot a comment
  in_comment = false
  body.each_char do |c|
    if c == "\n"
      line = +''
      in_comment = false
      cur << c
      next
    end
    line << c
    in_comment = true if !in_comment && line =~ /\A\s*--/
    case c
    when '{' then depth += 1; cur << c
    when '}' then depth -= 1; cur << c
    when ','
      if depth.zero? && !in_comment
        segs << cur
        cur = +''
      else
        cur << c
      end
    else cur << c
    end
  end
  segs << cur
end

def entry_name(seg)
  s = seg.gsub(/^\s*--.*$/, '').strip
  m = s.match(/\A([A-Za-z0-9][A-Za-z0-9-]*)(?::([A-Za-z0-9{},-]+))?/)
  m && [m[1], m[2]]
end

def entry_text(seg) = seg.gsub(/^\s*--.*$/, '').strip

# The segment naming dep in a build-depends field, with its text.
def find_entry(lines, hi, lo, dep, comp = nil)
  text = lines[hi..lo].join("\n")
  pre = text[/\A[ \t]*build-depends[ \t]*:/i]
  segs = segments(text[pre.size..])
  idx = segs.index do |seg|
    n = entry_name(seg)
    n && n[0] == dep && (comp.nil? || n[1].nil? || n[1] == comp)
  end
  idx && [pre, segs, idx]
end

# Removes the entries named dep (with the given component when the
# entry names one) from every build-depends field of the stanza;
# returns the number removed and the text of the last entry removed.
# lines is edited in place; the range shrinks.
def remove_dep!(lines, st, dep, comp = nil)
  removed = 0
  text = nil
  loop do
    hit = nil
    dep_fields(lines, st[:from], st[:to]).each do |hi, lo|
      found = find_entry(lines, hi, lo, dep, comp) or next
      hit = [hi, lo, *found]
      break
    end
    break unless hit
    hi, lo, pre, segs, idx = hit
    text = entry_text(segs.delete_at(idx))
    removed += 1
    rest = segs.join(',')
    new_lines = rest.strip.empty? ? [] : (pre + rest).split("\n")
    # the removal may leave a line of nothing but blanks
    new_lines.reject! { |l| l.strip.empty? }
    lines[hi..lo] = new_lines
    st[:to] -= (lo - hi + 1) - new_lines.size
  end
  [removed, text]
end

def names_dep?(lines, st, dep)
  dep_fields(lines, st[:from], st[:to]).any? do |hi, lo|
    find_entry(lines, hi, lo, dep)
  end
end

# Adds a build-depends field naming entry to the stanza, after its
# import lines or header. lines is edited in place; the range grows.
def add_dep!(lines, st, entry)
  rng = lines[st[:from]..st[:to]]
  first_field = rng.drop(1).find { |l| l.match?(/\A[ \t]+\S/) }
  ind = first_field ? first_field[/\A[ \t]*/] : '  '
  last_import = rng.rindex { |l| l.match?(/\A\s+import\s*:/i) }
  at = st[:from] + (last_import || 0) + 1
  lines.insert(at, "#{ind}build-depends: #{entry}")
  st[:to] += 1
end

# The common stanzas a stanza imports, transitively.
def commons_of(sts, st)
  seen = []
  queue = st[:imports].dup
  while (cn = queue.shift)
    next if seen.include?(cn)
    seen << cn
    cs = find_stanza(sts, 'common', cn)
    queue.concat(cs[:imports]) if cs
  end
  seen.map { |c| find_stanza(sts, 'common', c) }.compact
end

# The source directories of a component (its own and its common
# stanzas'), relative to the package directory, and its main-is file.
def source_dirs(lines, sts, st)
  dirs = []
  ([st] + commons_of(sts, st)).each do |s|
    v = field_value(lines, s[:from], s[:to], 'hs-source-dirs')
    dirs.concat(v.split(/[\s,]+/).reject(&:empty?)) if v
  end
  dirs = ['.'] if dirs.empty?
  main = field_value(lines, st[:from], st[:to], 'main-is')&.strip
  [dirs.uniq, main]
end

SOURCE_EXTS = %w[hs lhs hsc x y cpphs].freeze

# The source files of a component: the modules its stanza (and its
# common stanzas) list, every module field of the stanza counted, the
# ones under its conditionals included (hakyll's test suite lists its
# pandoc tests under a flag), plus main-is, found under its source
# dirs. A file under the dirs that no list names is not compiled by it
# (cabal-testsuite's fixtures sit beside its sources).
def component_files(lines, sts, st, pkg_dir)
  dirs, main = source_dirs(lines, sts, st)
  mods = ([st] + commons_of(sts, st)).flat_map do |s|
    %w[exposed-modules other-modules signatures].flat_map do |f|
      field_values(lines, s[:from], s[:to], f).flat_map do |v|
        v.gsub(/--.*/, '').split(/[\s,]+/).reject(&:empty?)
      end
    end
  end
  files = mods.flat_map do |m|
    dirs.flat_map do |d|
      base = File.join(pkg_dir, d, m.tr('.', '/'))
      SOURCE_EXTS.map { |e| "#{base}.#{e}" }
    end
  end
  files += dirs.map { |d| File.join(pkg_dir, d, main) } if main
  files.select { |f| File.file?(f) }.uniq
end

def macro_regex(dep)
  d = Regexp.escape(dep.tr('-', '_'))
  /\b(?:MIN_)?VERSION_#{d}\b/
end

# Resolves every use of dep's version macros in a file for the given
# version: MIN_VERSION_x(a,b,c) becomes 1 or 0, a definedness test 1
# (the macro was defined while the dependency was listed), the version
# string macro the version itself. Returns the number of sites.
def resolve_macros!(file, dep, version)
  d = Regexp.escape(dep.tr('-', '_'))
  text = File.read(file, encoding: 'UTF-8', invalid: :replace,
                         undef: :replace)
  n = 0
  ver = version.split('.').map(&:to_i)
  num = /\s*(\d+)\s*/
  text = text.gsub(/\bMIN_VERSION_#{d}\s*\(#{num},#{num},#{num}\)/) do
    n += 1
    want = [$1, $2, $3].map(&:to_i)
    ((ver + [0, 0, 0]).first(3) <=> want) >= 0 ? '1' : '0'
  end
  macro = /(?:MIN_)?VERSION_#{d}/
  text = text.gsub(/\bdefined\s*\(\s*#{macro}\s*\)/) { n += 1; '1' }
  text = text.gsub(/\bdefined\s+#{macro}\b/) { n += 1; '1' }
  text = text.gsub(/^(\s*#\s*)ifdef\s+#{macro}\b/) { n += 1; "#{$1}if 1" }
  text = text.gsub(/^(\s*#\s*)ifndef\s+#{macro}\b/) { n += 1; "#{$1}if 0" }
  text = text.gsub(/\bVERSION_#{d}\b/) { n += 1; "\"#{version}\"" }
  File.write(file, text) if n.positive?
  n
end

# The modules dep exposes, when dep is a local package of the plans.
def exposed_modules(dep, plans)
  unit = plans.values.flat_map { |p| p.by_id.values }.find do |u|
    u['pkg-name'] == dep && u['style'] == 'local'
  end
  dir = unit&.dig('pkg-src', 'path')
  cabal = dir && cabal_file(dir)
  return [] unless cabal
  lines = File.read(cabal, encoding: 'UTF-8', invalid: :replace,
                           undef: :replace).split("\n", -1)
  sts = stanzas(lines)
  lib = library_stanza(sts, lines) or return []
  v = field_value(lines, lib[:from], lib[:to], 'exposed-modules')
  v ? v.gsub(/--.*/, '').split(/[\s,]+/).reject(&:empty?) : []
end

# The module of a library stanza whose source file is found first.
def first_module_file(lines, sts, st, pkg_dir)
  v = field_value(lines, st[:from], st[:to], 'exposed-modules')
  return nil unless v
  dirs, = source_dirs(lines, sts, st)
  v.gsub(/--.*/, '').split(/[\s,]+/).reject(&:empty?).each do |m|
    dirs.each do |d|
      %w[hs lhs].each do |ext|
        f = File.join(pkg_dir, d, m.tr('.', '/') + '.' + ext)
        return f if File.file?(f)
      end
    end
  end
  nil
end

# Adds `import M ()` to a module, before its first import or after the
# module header. Returns false when the module already imports M.
def add_empty_import!(file, mod)
  src = File.read(file, encoding: 'UTF-8', invalid: :replace,
                        undef: :replace).split("\n", -1)
  imported = /\A\s*import\s+(qualified\s+)?#{Regexp.escape(mod)}\b/
  return false if src.any? { |l| l.match?(imported) }
  line = "import #{mod} ()  -- re-exported: keeps its package used"
  at = src.index { |l| l.match?(/\Aimport\b/) }
  at ||= begin
    header = src.index { |l| l.start_with?('module ') }
    w = header && (header...src.size).find do |i|
      src[i].match?(/\bwhere\s*(--.*)?\z/)
    end
    w && w + 1
  end
  return false unless at
  src.insert(at, line)
  File.write(file, src.join("\n"))
  true
end

def cabal_file(dir)
  c = Dir.glob(File.join(dir, '*.cabal'))
  c.size == 1 ? c.first : nil
end

# A wrapper intree.rb generated is edited at its source.
def redirect(cabal)
  head = File.read(cabal, encoding: 'UTF-8', invalid: :replace,
                          undef: :replace).lines.first(8).join
  m = head.match(%r{Generated by external-packages/intree\.rb from (\S+):})
  return [cabal, false] unless m
  src = File.expand_path(m[1], File.dirname(cabal))
  src = File.join(R, m[1]) unless File.file?(src)
  [src, true]
end

# Every an earlier pass put in: a field of its
# own goes, a token appended to a field is dropped.
def drop_opt_outs!(lines)
  n = 0
  lines.reject! do |l|
    hit = l.match?(/\A[ \t]*ghc-options[ \t]*:[ \t]*#{OPT_OUT}[ \t]*\z/i)
    n += 1 if hit
    hit
  end
  lines.map! do |l|
    if l.include?(OPT_OUT)
      n += 1
      l.sub(/[ \t]*#{OPT_OUT}/, '')
    else
      l
    end
  end
  n
end

# ---- the requests --------------------------------------------------------
Request = Struct.new(:cabal, :kind, :name, :dep, :comp, :unit, :log)
requests = []
unresolved = []
all_units = plans.values.flat_map { |p| p.by_id.values }
blocks.each do |b|
  unless b.unit
    unresolved << "#{b.log}:#{b.line}: no home unit in the message"
    next
  end
  plan = plan_for(plans, b.log)
  entry = plan && plan.by_id[b.unit]
  entry ||= plans.values.map { |p| p.by_id[b.unit] }.compact.first
  if entry.nil?
    # a component of a package built as one unit: the id is the
    # package's plus the component name
    base = all_units.find do |u|
      u['style'] == 'local' && b.unit.start_with?(u['id'] + '-')
    end
    if base
      entry = base.merge('component-name' =>
                         "?:#{b.unit.sub(base['id'] + '-', '')}")
    else
      unresolved << "#{b.log}:#{b.line}: unit #{b.unit} is in no plan"
      next
    end
  end
  dir = entry.dig('pkg-src', 'path')
  cabal = dir && cabal_file(dir)
  unless cabal
    unresolved << "#{b.log}:#{b.line}: #{b.unit}: no cabal file for " \
                  "#{dir.inspect}"
    next
  end
  cname = entry['component-name'] || 'lib'
  kind, name = case cname
               when 'lib' then ['library', nil]
               when /\Alib:(.+)/ then ['library', $1]
               when /\Aexe:(.+)/ then ['executable', $1]
               when /\Atest:(.+)/ then ['test-suite', $1]
               when /\Abench:(.+)/ then ['benchmark', $1]
               when /\A\?:(.+)/ then [nil, $1]
               end
  b.packages.each do |pkg, flag|
    dep = pkg.sub(/-\d[\d.]*\z/, '')
    comp = flag[/-package-id \S+-inplace-([A-Za-z0-9-]+)\z/, 1]
    comp = nil if comp && !flag.include?("#{dep}-")
    requests << Request.new(cabal, kind, name, dep, comp, b.unit,
                            File.basename(b.log))
  end
end
requests = requests.uniq { |r| [r.cabal, r.kind, r.name, r.dep, r.comp] }

def stanza_of(sts, lines, r)
  if r.kind == 'library' && r.name.nil?
    library_stanza(sts, lines)
  elsif r.kind
    find_stanza(sts, r.kind, r.name)
  else
    sts.find do |s|
      COMPONENT_KINDS.include?(s[:kind]) && s[:name] == r.name
    end
  end
end

def label(st) = st[:name] ? "#{st[:kind]} '#{st[:name]}'" : st[:kind]

actions = []
requests.group_by(&:cabal).each do |cabal, reqs|
  path, = redirect(cabal)
  unless File.file?(path)
    reqs.each do |r|
      unresolved << "#{r.log}: #{r.unit}: #{cabal}: source #{path} missing"
    end
    next
  end
  lines = File.read(path, encoding: 'UTF-8', invalid: :replace,
                          undef: :replace).split("\n", -1)
  trailing_newline = lines.last == '' ? (lines.pop; true) : false
  pkg_dir = File.dirname(cabal)
  changed = false
  moved = Set.new # [dep, common name] already moved out of a common stanza
  reqs.each do |r|
    sts = stanzas(lines)
    st = stanza_of(sts, lines, r)
    unless st
      actions << [r, 'no stanza', path]
      next
    end
    # a re-export: the library imports one of the modules
    reexp = field_value(lines, st[:from], st[:to], 'reexported-modules')
    if reexp
      names = reexp.gsub(/--.*/, '').split(',').map do |e|
        e.strip.sub(/\A[\w-]+:/, '').sub(/\s+as\s+.*\z/, '')
      end
      mods = names & exposed_modules(r.dep, plans)
      file = first_module_file(lines, sts, st, pkg_dir)
      if mods.any? && file
        done = opts[:apply] ? add_empty_import!(file, mods.first) : true
        rel = file.sub(pkg_dir + '/', '')
        actions << [r, "imported #{mods.first} () in #{rel} for the " \
                       're-export', path]
        changed ||= done
        next
      end
    end
    # the version macros of a dependency nothing imports
    users = component_files(lines, sts, st, pkg_dir).select do |f|
      File.read(f, encoding: 'UTF-8', invalid: :replace, undef: :replace)
          .match?(macro_regex(r.dep))
    end
    resolved = ''
    unless users.empty?
      version = versions[r.dep]
      if version.nil?
        actions << [r, "version of #{r.dep} unknown (macro in " \
                       "#{users.size} files)", path]
        next
      end
      n = users.sum do |f|
        opts[:apply] ? resolve_macros!(f, r.dep, version) : 1
      end
      rels = users.map { |f| f.sub(pkg_dir + '/', '') }.join(', ')
      resolved = " after resolving its version macros for #{version} in " \
                 "#{rels}#{" (#{n} sites)" if opts[:apply]}"
    end
    n, = remove_dep!(lines, st, r.dep, r.comp)
    if n.positive?
      changed = true
      actions << [r, "trimmed #{n}#{resolved}", path]
      next
    end
    # a shared common stanza: the dependency moves to the users
    commons = commons_of(sts, st).select { |c| names_dep?(lines, c, r.dep) }
    if commons.empty?
      actions << [r, 'not found', path]
      next
    end
    commons.each do |c|
      next if moved.include?([r.dep, c[:name]])
      moved << [r.dep, c[:name]]
      flagged = reqs.select { |x| x.dep == r.dep }
                    .map { |x| stanza_of(sts, lines, x) }.compact
      importers = sts.select do |s|
        COMPONENT_KINDS.include?(s[:kind]) &&
          commons_of(sts, s).include?(c)
      end
      users = importers.reject { |s| flagged.include?(s) }
      _, entry = remove_dep!(lines, c, r.dep)
      sts = stanzas(lines)
      users.each do |u|
        u2 = find_stanza(sts, u[:kind], u[:name]) or next
        next if names_dep?(lines, u2, r.dep)
        add_dep!(lines, u2, entry || r.dep)
        sts = stanzas(lines)
      end
      changed = true
      where = users.empty? ? 'no other component imports it' :
                "into #{users.map { |u| label(u) }.join(', ')}"
      actions << [r, "moved out of common stanza #{c[:name]} (#{where})" \
                     "#{resolved}", path]
    end
  end
  dropped = drop_opt_outs!(lines)
  changed ||= dropped.positive?
  if changed && opts[:apply]
    File.write(path, lines.join("\n") + (trailing_newline ? "\n" : ''))
  end
end

actions.sort_by { |r, _, p| [p, r.kind.to_s, r.name.to_s, r.dep] }
       .each do |r, a, p|
  comp = r.comp ? ":#{r.comp}" : ''
  puts "#{p.sub(R + '/', '')} [#{r.kind || '?'} #{r.name}] " \
       "#{r.dep}#{comp}: #{a}  (#{r.log}, #{r.unit})"
end
unresolved.each { |u| puts "unresolved: #{u}" }
tally = actions.map do |_, a, _|
  a.sub(/ \d+\z/, '').sub(/ after .*|\(.*/, '').strip
end.tally
mode = opts[:apply] ? 'applied' : 'dry run'
puts "#{blocks.size} blocks, #{requests.size} requests: " \
     "#{tally.map { |k, v| "#{k} #{v}" }.join(', ')} (#{mode})"
if opts[:json]
  rows = actions.map do |r, a, p|
    r.to_h.merge(action: a, path: p.sub(R + '/', ''))
  end
  File.write(opts[:json], JSON.pretty_generate(rows))
end
