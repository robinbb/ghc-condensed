#!/usr/bin/env ruby
# frozen_string_literal: true
# Trims the build-depends a warning-mode corpus run reported unused:
# every GHC-42258 block of the given logs names its home unit, the
# dist's plan.json files map the unit to a component and a package
# directory, and the component's stanza loses the entries no module
# imports. A dependency the stanza re-exports modules from, or one the
# sources use only through its MIN_VERSION_/VERSION_ CPP macros, is not
# trimmed: the stanza gets `-Wwarn=unused-packages` and the dependency
# stays for the report. A dependency found only in a `common` stanza the
# component imports is left for a hand edit, as is one not found at all.
# A wrapper package intree.rb generated is edited in the library's cabal
# file it was generated from (rerun intree.rb afterwards).
#
#   trim-deps.rb --dist DIST LOG... [--apply] [--json OUT]
require 'json'
require 'optparse'
require 'set'

R = '/home/anon/repos/robinbb/ghc-condensed'
opts = { apply: false, json: nil, dist: nil }
OptionParser.new do |o|
  o.on('--dist DIR') { |d| opts[:dist] = d }
  o.on('--apply') { opts[:apply] = true }
  o.on('--json FILE') { |f| opts[:json] = f }
end.parse!(ARGV)
abort 'trim-deps.rb --dist DIST LOG... [--apply] [--json OUT]' unless opts[:dist] && !ARGV.empty?

HEADER = /\A<no location info>: (?<sev>warning|error): \[GHC-42258\]/
UNIT = /but were not needed for compilation of \W(?<unit>[^\u2019'’]+)\W:/
ENTRY = /\A\s+- (?<pkg>\S+) \(exposed by flag (?<flag>[^)]+)\)\s*\z/

# ---- the plans -----------------------------------------------------------
Plan = Struct.new(:name, :by_id, :local_names)
plans = {}
Dir.glob([File.join(opts[:dist], 'cache', 'plan.json'), File.join(opts[:dist], 'projects', '*', 'cache', 'plan.json')]).each do |f|
  name = f.include?('/projects/') ? f[%r{/projects/([^/]+)/}, 1] : 'main'
  units = JSON.parse(File.read(f))['install-plan']
  by_id = units.to_h { |u| [u['id'], u] }
  local = units.select { |u| u['style'] == 'local' }.map { |u| u['pkg-name'] }.to_set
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
ARGV.flat_map { |a| File.directory?(a) ? Dir.glob(File.join(a, '*.log')).sort : [a] }.each do |log|
  lines = File.readlines(log, chomp: true, encoding: 'UTF-8', invalid: :replace, undef: :replace)
  lines.each_with_index do |line, i|
    m = HEADER.match(line) or next
    unit = nil
    packages = []
    j = i + 1
    while j < lines.size && lines[j].start_with?(' ')
      unit ||= UNIT.match(lines[j])&.[](:unit)
      e = ENTRY.match(lines[j])
      packages << [e[:pkg], e[:flag]] if e
      j += 1
    end
    blocks << Block.new(unit, m[:sev], packages, log, i + 1)
  end
end

# ---- cabal file surgery --------------------------------------------------
STANZA = /\A(library|executable|test-suite|benchmark|common|flag|source-repository|custom-setup|foreign-library)\b/i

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
    out << { kind: kind, name: name, from: i, to: lines.size - 1, header: l }
  end
  out.last[:to] = lines.size - 1 if out.any?
  out.each do |s|
    imp = lines[s[:from]..s[:to]].find { |l| l.match?(/\A\s+import\s*:/i) }
    s[:imports] = imp ? imp.sub(/\A\s+import\s*:/i, '').sub(/--.*/, '').split(',').map(&:strip).reject(&:empty?) : []
  end
  out
end

def find_stanza(sts, kind, name)
  sts.find { |s| s[:kind] == kind && (name.nil? ? s[:name].nil? : s[:name] == name) }
end

# An old cabal file keeps its library's fields in the header, before any
# stanza; that header is then the library stanza.
def library_stanza(sts, lines)
  find_stanza(sts, 'library', nil) || begin
    first = sts.find { |s| s[:kind] }
    to = first ? first[:from] - 1 : lines.size - 1
    { kind: 'library', name: nil, from: 0, to: to, header: '', imports: [] } if lines[0..to].any? { |l| l.match?(/\A(exposed-modules|build-depends)\s*:/i) }
  end
end

def indent_of(l) = l[/\A[ \t]*/].size

# The build-depends fields in a line range: [header index, last index].
def dep_fields(lines, from, to)
  fields = []
  i = from
  while i <= to
    l = lines[i]
    if l.match?(/\A[ \t]*build-depends[ \t]*:/i)
      ind = indent_of(l)
      j = i + 1
      j += 1 while j <= to && (lines[j].strip.empty? ? (k = (j + 1..to).find { |x| !lines[x].strip.empty? }; k && indent_of(lines[k]) > ind) : indent_of(lines[j]) > ind)
      fields << [i, j - 1]
      i = j
    else
      i += 1
    end
  end
  fields
end

# Split a body on the commas outside braces, keeping the text of each
# segment.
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

# Removes the entries named dep (with the given component when the
# entry names one) from every build-depends field of the range; returns
# the number removed. lines is edited in place; the range shrinks.
def remove_dep!(lines, st, dep, comp)
  removed = 0
  loop do
    fields = dep_fields(lines, st[:from], st[:to])
    hit = nil
    fields.each do |hi, lo|
      text = lines[hi..lo].join("\n")
      pre = text[/\A[ \t]*build-depends[ \t]*:/i]
      body = text[pre.size..]
      segs = segments(body)
      idx = segs.index do |seg|
        n = entry_name(seg)
        n && n[0] == dep && (comp.nil? || n[1].nil? || n[1] == comp)
      end
      next unless idx
      segs.delete_at(idx)
      hit = [hi, lo, pre, segs]
      break
    end
    break unless hit
    hi, lo, pre, segs = hit
    removed += 1
    rest = segs.join(',')
    new_lines = if rest.strip.empty?
                  []
                else
                  (pre + rest).split("\n")
                end
    lines[hi..lo] = new_lines
    st[:to] -= (lo - hi + 1) - new_lines.size
  end
  removed
end

def add_opt_out!(lines, st)
  flag = '-Wwarn=unused-packages'
  rng = lines[st[:from]..st[:to]]
  return false if rng.any? { |l| l.include?(flag) }
  i = rng.index { |l| l.match?(/\A[ \t]+ghc-options[ \t]*:/i) }
  if i
    lines[st[:from] + i] = lines[st[:from] + i].rstrip + ' ' + flag
  else
    body_ind = rng.drop(1).find { |l| l.match?(/\A[ \t]+\S/) }&.then { |l| l[/\A[ \t]*/] } || '  '
    last = st[:to]
    last -= 1 while last > st[:from] && lines[last].strip.empty?
    lines.insert(last + 1, "#{body_ind}ghc-options: #{flag}")
    st[:to] += 1
  end
  true
end

def cabal_file(dir)
  c = Dir.glob(File.join(dir, '*.cabal'))
  c.size == 1 ? c.first : nil
end

def macro_used?(dir, dep)
  d = dep.tr('-', '_')
  pat = "(MIN_)?VERSION_#{Regexp.escape(d)}\\b"
  files = Dir.glob(File.join(dir, '**', '*.{hs,lhs,hsc,x,y,c,h,cpphs}')).reject { |f| f.include?('/dist') }
  files.any? { |f| File.read(f, encoding: 'UTF-8', invalid: :replace, undef: :replace).match?(Regexp.new(pat)) }
end

# ---- the requests ----------------------------------------------------------
Request = Struct.new(:cabal, :kind, :name, :dep, :comp, :unit, :log, :reason)
requests = []
unresolved = []
blocks.each do |b|
  unless b.unit
    unresolved << "#{b.log}:#{b.line}: no home unit in the message"
    next
  end
  plan = plan_for(plans, b.log)
  entry = plan && plan.by_id[b.unit]
  entry ||= plans.values.map { |p| p.by_id[b.unit] }.compact.first
  if entry.nil?
    # a component of a package built as one unit: the id is the package's
    # plus the component name
    base = plans.values.flat_map { |p| p.by_id.values }.find { |u| u['style'] == 'local' && b.unit.start_with?(u['id'] + '-') }
    if base
      entry = base.merge('component-name' => "?:#{b.unit.sub(base['id'] + '-', '')}")
    else
      unresolved << "#{b.log}:#{b.line}: unit #{b.unit} is in no plan"
      next
    end
  end
  dir = entry.dig('pkg-src', 'path')
  cabal = dir && cabal_file(dir)
  unless cabal
    unresolved << "#{b.log}:#{b.line}: #{b.unit}: no cabal file for #{dir.inspect}"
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
    requests << Request.new(cabal, kind, name, dep, comp, b.unit, File.basename(b.log), nil)
  end
end

# A wrapper intree.rb generated is edited at its source.
def redirect(cabal)
  head = File.read(cabal, encoding: 'UTF-8', invalid: :replace, undef: :replace).lines.first(8).join
  m = head.match(/Generated by external-packages\/intree\.rb from (\S+):/)
  return [cabal, false] unless m
  src = File.expand_path(m[1], File.dirname(cabal))
  src = File.join(R, m[1]) unless File.file?(src)
  [src, true]
end

actions = []
# a component's block appears once per cabal invocation that ran its
# dependency analysis (the build, then the build with tests)
requests = requests.uniq { |r| [r.cabal, r.kind, r.name, r.dep, r.comp] }
requests.group_by(&:cabal).each do |cabal, reqs|
  path, generated = redirect(cabal)
  unless File.file?(path)
    reqs.each { |r| unresolved << "#{r.log}: #{r.unit}: #{cabal}: source #{path} missing" }
    next
  end
  lines = File.read(path, encoding: 'UTF-8', invalid: :replace, undef: :replace).split("\n", -1)
  trailing_newline = lines.last == '' ? (lines.pop; true) : false
  pkg_dir = File.dirname(cabal)
  changed = false
  reqs.each do |r|
    sts = stanzas(lines)
    st = if r.kind == 'library' && r.name.nil?
           library_stanza(sts, lines)
         elsif r.kind
           find_stanza(sts, r.kind, r.name)
         else
           sts.find { |s| %w[library executable test-suite benchmark].include?(s[:kind]) && s[:name] == r.name }
         end
    unless st
      actions << [r, 'no stanza', path]
      next
    end
    has_reexports = lines[st[:from]..st[:to]].any? { |l| l.match?(/\A\s+reexported-modules\s*:/i) }
    if has_reexports || macro_used?(pkg_dir, r.dep)
      why = has_reexports ? 'reexported-modules' : "CPP macro VERSION_#{r.dep.tr('-', '_')}"
      added = add_opt_out!(lines, st)
      changed ||= added
      actions << [r, "kept (#{why}); -Wwarn=unused-packages #{added ? 'added' : 'present'}", path]
      next
    end
    n = remove_dep!(lines, st, r.dep, r.comp)
    if n.positive?
      changed = true
      actions << [r, "trimmed #{n}", path]
    else
      # the common stanzas the component imports, transitively; a
      # dependency found only there is shared with other components, so
      # the component opts down to the warning and the report keeps it
      seen = []
      queue = st[:imports].dup
      while (cn = queue.shift)
        next if seen.include?(cn)
        seen << cn
        cs = find_stanza(sts, 'common', cn)
        queue.concat(cs[:imports]) if cs
      end
      commons = seen.map { |c| find_stanza(sts, 'common', c) }.compact
      in_common = commons.select do |c|
        dep_fields(lines, c[:from], c[:to]).any? do |hi, lo|
          segments(lines[hi..lo].join("\n").sub(/\A[ \t]*build-depends[ \t]*:/i, '')).any? { |s| (e = entry_name(s)) && e[0] == r.dep }
        end
      end
      unless in_common.empty?
        added = add_opt_out!(lines, st)
        changed ||= added
        actions << [r, "kept (common stanza #{in_common.map { |c| c[:name] }.join(', ')}); -Wwarn=unused-packages #{added ? 'added' : 'present'}", path]
        next
      end
      if ENV['TRIM_DEBUG'] && path.include?(ENV['TRIM_DEBUG'])
        $stderr.puts "debug #{path} stanza #{st[:kind]} #{st[:name]} lines #{st[:from]}..#{st[:to]} imports #{st[:imports].inspect}"
        dep_fields(lines, st[:from], st[:to]).each do |hi, lo|
          body = lines[hi..lo].join("\n").sub(/\A[ \t]*build-depends[ \t]*:/i, '')
          $stderr.puts "  field #{hi}..#{lo}: #{segments(body).map { |s| entry_name(s).inspect }.join(' ')}"
        end
        $stderr.puts "  looking for #{r.dep.inspect} comp #{r.comp.inspect}"
      end
      actions << [r, in_common.empty? ? 'not found' : "in common stanza #{in_common.map { |c| c[:name] }.join(', ')}", path]
    end
  end
  if changed && opts[:apply]
    File.write(path, lines.join("\n") + (trailing_newline ? "\n" : ''))
  end
  actions.last[2] = path if generated && actions.any?
end

actions.sort_by { |r, a, p| [p, r.kind.to_s, r.name.to_s, r.dep] }.each do |r, a, p|
  puts "#{p.sub(R + '/', '')} [#{r.kind || '?'} #{r.name}] #{r.dep}#{r.comp ? ':' + r.comp : ''}: #{a}  (#{r.log}, #{r.unit})"
end
unresolved.each { |u| puts "unresolved: #{u}" }
tally = actions.map { |_, a, _| a.sub(/ \d+\z/, '').sub(/;.*/, '') }.tally
puts "#{blocks.size} blocks, #{requests.size} requests: #{tally.map { |k, v| "#{k} #{v}" }.join(', ')}#{opts[:apply] ? ' (applied)' : ' (dry run)'}"
if opts[:json]
  File.write(opts[:json], JSON.pretty_generate(actions.map { |r, a, p| r.to_h.merge(action: a, path: p.sub(R + '/', '')) }))
end
