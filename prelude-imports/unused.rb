#!/usr/bin/env ruby
# frozen_string_literal: true

# unused.rb: the companion of the unused-import error.
#
#   ruby prelude-imports/unused.rb parse (--root DIR | --corpus [--classify]) \
#        [--json OUT] LOG...
#   ruby prelude-imports/unused.rb trim [--dry-run] [--class C,...] [--home-empty] SITES.json
#
# `parse` lists every unused-import site in GHC output, warning or error
# alike (GHC-66111: a whole import is redundant; GHC-38856: listed names
# are), attributing each to a file. Under --root the paths are relative to
# DIR. Under --corpus the warned path is located in the corpus package
# directories (a tier log searches the manifest's tier packages, a
# build-<project>.log the project's entries and private copies), the
# nearest preceding "Compiling" line decides an ambiguous path, and with
# --classify each line is marked `fork` (added by the fork's edits: a git
# diff of the clone, or of the tree against the pristine absorption commit)
# or `upstream`. `trim` deletes what the sites name, a whole import
# declaration or the listed names of an import list, bottom-up per file, and
# reports every site it could not place.
require 'json'
require 'optparse'
require 'open3'
require 'set'
require 'yaml'

REPO = File.expand_path('..', __dir__)
EP = File.join(REPO, 'external-packages')
CACHE = File.expand_path('~/.cache/cabal/packages/hackage.haskell.org')
PRISTINE_COMMIT = '3434aec468' # the corpus's pristine sources, absorbed 2026-11-30
FORK_POINT = '3d326d7d28'      # the upstream GHC commit the fork started from

HEADER = /\A(?<path>\S+?):(?:(?<line>\d+):(?<col>\d+(?:-\d+)?)|\((?<line2>\d+),\d+\)-\(\d+,\d+\)): (?:(?:warning|error): )?\[GHC-(?:66111|38856)\]/
COMPILING = /Compiling\s+\S+\s+\(\s*([^,]+),\s*([^,\s)]+)/
PKGVER_IN = %r{/x86_64-linux/ghc-[^/]+/([^/]+)/}
SNIPPET = /\A\s*(\d+) \| (.*)\z/
SRC_EXT = Set.new(%w[.hs .lhs .hsc .hs-boot .hsig .bkp .x .y .chs .cpphs])

def squeeze(s) = s.gsub(/\s+/, ' ').strip

def classify_message(text)
  case text
  when /\AThe (qualified )?import of ‘([^’]+)’ is redundant/
    [$1 ? 'qualified' : 'whole', $2, nil]
  when /\AThe (?:qualified )?import of ‘([^’]+)’ from module ‘([^’]+)’ is redundant/
    ['names', $2, $1.split(/,\s*/)]
  else
    ['other', nil, nil]
  end
end

# ---- parse ------------------------------------------------------------------

def manifest
  @manifest ||= YAML.load_file(File.join(EP, 'manifest.yaml'))['packages'].select { |e| e['path'] }
end

def projects = manifest.filter_map { |e| e['project'] }.uniq

def candidates(log)
  proj = File.basename(log)[/\Abuild-(.+)\.log\z/, 1]
  if projects.include?(proj)
    own = manifest.select { |e| e['project'] == proj }.map { |e| [e['name'], File.join(EP, e['path']), e] }
    vend = Dir.glob(File.join(EP, 'projects', proj, 'vendored', '*')).select { |d| File.directory?(d) }
              .map { |d| ["#{proj}:#{File.basename(d)}", d, nil] }
    own + vend
  else
    manifest.reject { |e| e['project'] }.map { |e| [e['name'], File.join(EP, e['path']), e] }
  end
end

# Every source file under dir, following symlinked directories once.
def walk(dir, rel, seen, &blk)
  real = begin
    File.realpath(dir)
  rescue StandardError
    return
  end
  return unless seen.add?(real)

  Dir.each_child(dir) do |c|
    p = File.join(dir, c)
    r = rel.empty? ? c : "#{rel}/#{c}"
    if File.directory?(p)
      walk(p, r, seen, &blk) unless c.start_with?('.') || %w[dist dist-newstyle].include?(c)
    elsif SRC_EXT.include?(File.extname(c)) || c.end_with?('.hs-boot')
      blk.call(r)
    end
  end
end

INDEX = {}
def index_for(log)
  key = projects.include?(File.basename(log)[/\Abuild-(.+)\.log\z/, 1]) ? File.basename(log) : 'tiers'
  INDEX[key] ||= begin
    idx = Hash.new { |h, k| h[k] = [] }
    candidates(log).each do |label, dir, entry|
      next unless File.directory?(dir)

      walk(dir, '', Set.new) { |rel| idx[rel] << [label, dir, entry] }
    end
    idx
  end
end

def parse_log(logfile, root: nil, cwd_log: false)
  root = File.basename(logfile, '.log').tr('%', '/') if cwd_log
  parse_lines(File.readlines(logfile, chomp: true), logfile, root: root, cwd_log: cwd_log)
end

def parse_lines(lines, logfile, root: nil, cwd_log: false)
  idx = root ? nil : index_for(logfile)
  pkg_for_path = {}
  last_building = nil
  sites = []
  i = 0
  while i < lines.size
    l = lines[i]
    if (m = COMPILING.match(l))
      pm = PKGVER_IN.match(m[2])
      pkg_for_path[m[1].strip] = pm[1] if pm
    elsif (m = /\ABuilding .* for (\S+?)\.\.\.\z/.match(l))
      last_building = m[1]
    elsif (m = HEADER.match(l))
      path = m[:path]
      line = (m[:line] || m[:line2]).to_i
      msg = []
      source = nil
      j = i + 1
      while j < lines.size && lines[j] =~ /\A(?:\s+\S|\d+ \|)/
        if (sm = SNIPPET.match(lines[j]))
          source ||= sm[2] if sm[1].to_i == line
        elsif lines[j] !~ /\A\s*\|/
          msg << lines[j]
        end
        j += 1
      end
      kind, mod, names = classify_message(squeeze(msg.join(' ')))
      if root
        label = cwd_log ? root.sub(%r{\A.*/external-packages/}, '') : 'tree'
        label, dir, entry, attrib = [label, root, nil, cwd_log ? 'cwd' : 'root']
      else
        hits = idx[path]
        # a path several packages share (test/Spec.hs): the quoted source line
        # picks the file that has it
        if hits.size > 1 && source
          by_text = hits.select { |hh| (File.readlines(File.join(hh[1], path))[line - 1] || '').strip == source.strip rescue false }
          hits = by_text unless by_text.empty?
        end
        label, dir, entry, attrib =
          if hits.size == 1 then hits[0] + ['file']
          elsif hits.size > 1 && (pv = pkg_for_path[path]) && (h = hits.find { |hh| pv.start_with?(hh[0]) || hh[0].end_with?(pv) })
            h + ['file+compiling']
          elsif hits.size > 1 && last_building && (h = hits.find { |hh| last_building.start_with?(hh[0]) || hh[0].end_with?(last_building) })
            h + ['file+building']
          elsif hits.size > 1 then hits[0] + ['file-ambiguous']
          elsif path.start_with?('/') then ['generated', nil, nil, 'generated']
          else ['unknown', nil, nil, 'none']
          end
      end
      sites << { 'log' => File.basename(logfile), 'pkg' => label, 'dir' => dir, 'attrib' => attrib,
                 'tier' => entry && entry['tier'], 'path' => path, 'line' => line, 'kind' => kind,
                 'mod' => mod, 'names' => names, 'source' => source }
      i = j - 1
    end
    i += 1
  end
  sites
end

# ---- classification (corpus) ------------------------------------------------

def added_ranges(diff)
  diff.scan(/^@@ -\d+(?:,\d+)? \+(\d+)(?:,(\d+))? @@/).filter_map do |start, len|
    len = len ? len.to_i : 1
    len.zero? ? nil : (start.to_i..(start.to_i + len - 1))
  end
end

RANGES = {}
def classify_site(site)
  return 'generated' if site['attrib'] == 'generated'
  return 'no-dir' unless site['dir']

  file = File.join(site['dir'], site['path'])
  return 'no-file' unless File.file?(file)

  real = File.realpath(file)
  rel = real.delete_prefix(REPO + '/')
  ranges = RANGES[rel] ||= begin
    # a corpus file: the pristine commit; in-tree code reached through the
    # corpus (the libtests links): the fork point or the file's first commit
    ref = if rel.start_with?('external-packages/')
            PRISTINE_COMMIT
          else
            _, st = Open3.capture2e('git', '-C', REPO, 'cat-file', '-e', "#{FORK_POINT}:#{rel}")
            st.success? ? FORK_POINT : Open3.capture2('git', '-C', REPO, 'log', '--diff-filter=A', '--format=%H', '--', rel)[0].split.last
          end
    diff, = Open3.capture2('git', '-C', REPO, 'diff', '-U0', ref, '--', rel)
    added_ranges(diff)
  end
  ranges.any? { |r| r.cover?(site['line']) } ? 'fork' : 'upstream'
end

# ---- trim -------------------------------------------------------------------

IMPORT_RE = /\A(?<pre>>?[ \t]*)import\s+(?:\{-#\s*SOURCE\s*#-\}\s+)?(?:(?:qualified|safe)\s+)*(?:"[^"]*"\s+)?(?:qualified\s+)?(?<mod>[A-Z][\w.']*)/
COMMENT = /(?<![!#$%&*+.\/<=>?@\\^|~:-])--+(?![!#$%&*+.\/<=>?@\\^|~:]).*\z/

def code_of(line) = line.sub(/\A>/, ' ')
def indent_of(code) = code[/\A[ \t]*/].size
def strip_comments(s) = s.gsub(/\{-.*?-\}/m, '').sub(COMMENT, '')
def paren_delta(line) = (c = strip_comments(code_of(line))).count('(') - c.count(')')

# The last line index of the import declaration starting at line `start`.
def decl_end(lines, start)
  depth = paren_delta(lines[start])
  base = indent_of(code_of(lines[start]))
  i = start
  while i + 1 < lines.size
    nxt = code_of(lines[i + 1])
    if depth > 0 || (nxt =~ /\A[ \t]+(\(|hiding\b|as\b)/ && indent_of(nxt) > base)
      i += 1
      depth += paren_delta(lines[i])
      next
    end
    break
  end
  i
end

# Offsets of the top-level items of a comma-separated list text.
def split_top(text)
  items = []
  depth = 0
  start = 0
  i = 0
  while i < text.size
    ch = text[i]
    if ch == '-' && text[i, 2] == '--' && text[(i - 1)..i] !~ /[!#$%&*+.\/<=>?@\\^|~:]-/ && text[i + 2] !~ /[!#$%&*+.\/<=>?@\\^|~:]/
      i = (text.index("\n", i) || text.size)
      next
    end
    if ch == '{' && text[i, 2] == '{-'
      i = (text.index('-}', i) || text.size - 2) + 2
      next
    end
    case ch
    when '(' then depth += 1
    when ')' then depth -= 1
    when ','
      if depth.zero?
        items << [start, i]
        start = i + 1
      end
    end
    i += 1
  end
  items << [start, text.size]
  items.map { |s, e| t = text[s...e]; l = t[/\A\s*/].size; r = t[/\s*\z/].size; [s + l, e - r] }.reject { |s, e| e <= s }
end

def item_head(item)
  t = strip_comments(item).strip.sub(/\A(type|pattern|data)\s+/, '')
  if t.start_with?('(')
    [t[1...(t.index(')') || t.size)].strip, nil]
  else
    head = t[/\A[\w.']+#*/] || t # a MagicHash name keeps its hashes
    rest = t[head.size..].strip
    sub = rest.start_with?('(') ? rest[1...-1] : nil
    [head, sub]
  end
end

def bare(name) = name.strip.sub(/\A\((.*)\)\z/, '\1')

# Removes the named items from the import list of the declaration `text`.
# Returns [new_text, unmatched names].
def remove_names(text, names)
  m = text.match(IMPORT_RE) or return [text, names]
  pos = m.end(0)
  loop do
    rest = text[pos..]
    if (k = rest.match(/\A\s*(qualified|hiding|as\s+[A-Z][\w.']*)/)) then pos += k.end(0)
    elsif (k = rest.match(/\A\s*(\{-.*?-\}|#{COMMENT.source.sub(/\.\*\\z/, '[^\n]*')})/m)) then pos += k.end(0)
    elsif (k = rest.match(/\A\s+/)) then pos += k.end(0)
    else break
    end
  end
  return [text, names] unless text[pos] == '('

  depth = 0
  close = nil
  (pos...text.size).each do |i|
    case text[i]
    when '(' then depth += 1
    when ')'
      depth -= 1
      if depth.zero?
        close = i
        break
      end
    end
  end
  return [text, names] unless close

  inner = text[(pos + 1)...close]
  items = split_top(inner).map { |s, e| [s + pos + 1, e + pos + 1] }
  wanted = names.map do |n|
    if (pm = n.match(/\A([^(]+)\((.*)\)\z/)) then [:sub, pm[1].strip, pm[2].strip]
    else [:head, bare(n)]
    end
  end
matched = Set.new
ops = [] # [start, end, replacement or nil]
# GHC names an unused method or record field bare (`return`) when the
# source lists it under its class (`Monad(return)`), and names an unused
# field with its parent (`Args(maxSuccess)`) when the source imports the
# field bare; both directions are matched here.
items.each do |s, e|
  item = text[s...e]
  head, sub = item_head(item)
  parts = sub ? split_top(sub).map { |ss, se| sub[ss...se] } : []
  kill = wanted.select { |x| (x[0] == :head && x[1] == head) || (x[0] == :sub && x[2] == head && !sub) }
  unless kill.empty?
    matched.merge(kill)
    # the names listed under a deleted item count as handled
    parts.each { |pt| wanted.each { |x| matched << x if (x[0] == :head && bare(x[1]) == bare(pt)) || (x[0] == :sub && x[1] == head && bare(x[2]) == bare(pt)) } }
    ops << [s, e, nil]
    next
  end
  next if sub.nil?

  keep = parts.reject do |pt|
    hit = wanted.find do |x|
      if x[0] == :sub then x[1] == head && (x[2] == '..' ? pt.strip == '..' : bare(x[2]) == bare(pt))
      else bare(x[1]) == bare(pt)
      end
    end
    matched << hit if hit
    hit
  end
  next if keep.size == parts.size

  prefix = item[/\A(type|pattern|data)\s+/] || ''
  new_item = keep.empty? ? "#{prefix}#{head}" : "#{prefix}#{head}(#{keep.join(', ')})"
  ops << [s, e, new_item]
end
  unmatched = (wanted - matched.to_a).map { |x| x[0] == :sub ? "#{x[1]}(#{x[2]})" : x[1] }
  return [text, unmatched] if ops.empty?

  ops.sort_by { |s, _, _| -s }.each do |s, e, rep|
    if rep
      text = text[0...s] + rep + text[e..]
      next
    end
    before = text[0...s]
    after = text[e..]
    if (pc = before.rindex(',')) && before[pc..] !~ /\n/
      # leading-comma style, or an item that follows another on its line
      text = before[0...pc].rstrip + after
    elsif (fc = after.index(',')) && after[0...fc] =~ /\A\s*\z/
      tail = after[(fc + 1)..]
      text = before + tail.sub(/\A[ \t]*/, '')
    elsif (pc = before.rindex(','))
      text = before[0...pc].rstrip + after
    else
      text = before + after
    end
  end
  text = text.gsub(/\(\s*,/, '(').gsub(/,\s*\)/, ')').gsub(/,(\s*),/, ',\1')
  [text, unmatched]
end

# How many other sources of the package (the nearest directory holding a
# cabal file) `#include` this file.
INCLUDERS = {}
def includers_of(file)
  dir = File.dirname(file)
  dir = File.dirname(dir) while dir != '/' && Dir.glob(File.join(dir, '*.cabal')).empty?
  return 0 if dir == '/'

  INCLUDERS[dir] ||= begin
    counts = Hash.new(0)
    # the libtests wrappers reach their sources through symbolic links
    srcs = []
    walk(dir, '', Set.new) { |rel| srcs << File.join(dir, rel) if rel =~ /\.(hs|lhs|hsc)\z/ }
    srcs.each do |f|
      File.foreach(f) do |l|
        next unless (m = l.match(/\A\s*#\s*include\s+"([^"]+\.(?:hs|lhs|hsc))"/))
        counts[File.basename(m[1])] += 1
      end
    rescue StandardError
      next
    end
    counts
  end
  INCLUDERS[dir][File.basename(file)]
end

HOME_EXTS = %w[.hs .lhs .hsig .hs-boot .hsc .x .y].freeze

# Whether a module is one of the test's own: a source file for it beside the
# importing file or anywhere under the test's directory (the nearest
# ancestor holding a .T file or a Makefile), or a module or signature of the
# same backpack file.
def home_module?(file, mod)
  rel = mod.tr('.', '/')
  return true if file.end_with?('.bkp') && File.read(file) =~ /^\s*(?:module|signature)\s+#{Regexp.escape(mod)}\b/

  dir = File.dirname(file)
  return true if HOME_EXTS.any? { |e| File.exist?(File.join(dir, rel + e)) }

  root = dir
  until Dir.glob(File.join(root, '*.T')).any? || File.exist?(File.join(root, 'Makefile')) || File.dirname(root) == root
    root = File.dirname(root)
  end
  return false if File.dirname(root) == root

  HOME_EXTS.any? { |e| Dir.glob(File.join(root, '**', rel + e)).any? } ||
    Dir.glob(File.join(root, '**', '*.bkp')).any? { |b| File.read(b) =~ /^\s*(?:module|signature)\s+#{Regexp.escape(mod)}\b/ }
end

def trim_file(file, sites, dry_run)
  lines = File.readlines(file)
  report = []
  # A file compiled more than once (an included template, a module shared by
  # a library and its tests under CPP) reports each compilation's unused
  # imports separately: only a site every compilation reports is safe to
  # apply, the others depend on the configuration.
  counts = sites.group_by { |x| [x['line'], x['kind'], x['mod'], (x['names'] || []).sort] }.transform_values(&:size)
  most = [counts.values.max, 1 + includers_of(file)].max
  sites = sites.uniq { |x| [x['line'], x['kind'], x['mod'], (x['names'] || []).sort] }
  sites = sites.reject do |x|
    c = counts[[x['line'], x['kind'], x['mod'], (x['names'] || []).sort]]
    next false if c == most

    report << "#{file}:#{x['line']}: reported by #{c} of #{most} compilations; left alone"
    true
  end
  decls = Hash.new { |h, k| h[k] = { whole: false, names: [] } }
  sites.each do |s|
    idx = s['line'] - 1
    unless (0...lines.size).cover?(idx)
      report << "#{file}:#{s['line']}: beyond the file"
      next
    end
    start = nil
    k = idx
    while k >= 0 && k > idx - 300
      if (m = IMPORT_RE.match(code_of(lines[k]).sub(/\A /, ''))) && m[:mod] == s['mod']
        start = k
        break
      end
      # a continuation line of a declaration is indented; a declaration or
      # anything at the margin above the reported line ends the search
      break if k < idx && code_of(lines[k]) =~ /\A\S/ && code_of(lines[k]) !~ /\A\s*import\b/ && s['kind'] != 'names'

      k -= 1
    end
    unless start
      report << "#{file}:#{s['line']}: no import of #{s['mod']} found above"
      next
    end
    # the quoted source line must still be there: a site from an earlier
    # state of the file would otherwise hit another import of the module
    # GHC expands tabs in the quoted line, so whitespace is compared collapsed
    if s['source'] && code_of(lines[idx]).strip.gsub(/\s+/, ' ') != s['source'].strip.gsub(/\s+/, ' ')
      report << "#{file}:#{s['line']}: source line differs from the report; stale site"
      next
    end
    # without a quoted line (the testsuite drops the carets) the reported
    # line itself has to be the import, or hold one of the names: a stale
    # site would otherwise reach another import of the module above
    if s['source'].nil? && start != idx &&
       !(s['kind'] == 'names' && s['names'].any? { |n| code_of(lines[idx]).include?(n.sub(/\(.*/, '')) })
      report << "#{file}:#{s['line']}: the reported line is not the import; stale site"
      next
    end
    if s['kind'] == 'names'
      decls[start][:names].concat(s['names'])
    else
      decls[start][:whole] = true
    end
  end
  changed = false
  decls.keys.sort.reverse_each do |start|
    d = decls[start]
    fin = decl_end(lines, start)
    if lines[start..fin].any? { |l| l =~ /\A\s*#\s*(if|else|elif|endif|include|define)/ }
      report << "#{file}:#{start + 1}: declaration spans a preprocessor line; left alone"
      next
    end
    if d[:whole] && $home_empty && (m = IMPORT_RE.match(code_of(lines[start]).sub(/\A /, ''))) && home_module?(file, m[:mod])
      # the import existed for the module graph, which a test may be about
      head = lines[start][/\A[ \t>]*import\s+(?:\{-#\s*SOURCE\s*#-\}\s+)?(?:(?:qualified|safe)\s+)*(?:"[^"]*"\s+)?(?:qualified\s+)?[A-Z][\w.']*/]
      lines[start..fin] = [head + " ()\n"]
      changed = true
      next
    end
    if d[:whole]
      lines.slice!(start..fin)
      # one blank line where the declaration separated two blank lines
      lines.delete_at(start) if start < lines.size && start.positive? && lines[start].strip.empty? && lines[start - 1].strip.empty?
      changed = true
      next
    end
    text = lines[start..fin].join
    new_text, unmatched = remove_names(text, d[:names].uniq)
    unmatched.each { |n| report << "#{file}:#{start + 1}: name #{n} not found in the import list" }
    next if new_text == text

    new_lines = new_text.lines
    new_lines.reject! { |l| l.strip.empty? || l.strip == '>' }
    lines[start..fin] = new_lines
    changed = true
  end
  if changed && !dry_run
    File.write(file, lines.join)
  elsif changed && dry_run
    tmp = File.join(ENV.fetch('TMPDIR', '/tmp'), "unused-trim-#{Process.pid}")
    File.write(tmp, lines.join)
    diff, = Open3.capture2('diff', '-u', file, tmp)
    puts diff
  end
  [changed, report]
end

# ---- main -------------------------------------------------------------------

if $PROGRAM_NAME == __FILE__
cmd = ARGV.shift
case cmd
when 'parse'
  opts = { root: nil, corpus: false, classify: false, json: nil, cwd_logs: false }
  OptionParser.new do |o|
    o.on('--root DIR') { |v| opts[:root] = File.expand_path(v) }
    o.on('--cwd-logs', 'each LOG is named after the compilation directory, / as %') { opts[:cwd_logs] = true }
    o.on('--corpus') { opts[:corpus] = true }
    o.on('--classify') { opts[:classify] = true }
    o.on('--json FILE') { |v| opts[:json] = v }
  end.parse!
  abort 'parse: --root DIR, --corpus or --cwd-logs' unless opts[:root] || opts[:corpus] || opts[:cwd_logs]
  sites = ARGV.flat_map { |f| parse_log(f, root: opts[:root], cwd_log: opts[:cwd_logs]) }
  sites.each { |s| s['class'] = classify_site(s) } if opts[:classify]
  File.write(opts[:json], JSON.pretty_generate(sites)) if opts[:json]
  mods = ->(ss) { ss.map { |s| [s['dir'], s['path']] }.uniq.size }
  puts "sites: #{sites.size}; modules: #{mods.(sites)}; packages: #{sites.map { |s| s['pkg'] }.uniq.size}"
  puts "attribution: #{sites.map { |s| s['attrib'] }.tally.inspect}"
  puts "kind: #{sites.map { |s| s['kind'] }.tally.inspect}"
  puts "class: #{sites.map { |s| s['class'] }.tally.inspect}" if opts[:classify]
  puts "by log: #{sites.group_by { |s| s['log'] }.transform_values(&:size).inspect}"
when 'trim'
  opts = { dry_run: false, classes: nil }
  OptionParser.new do |o|
    o.on('--dry-run') { opts[:dry_run] = true }
    o.on('--class LIST') { |v| opts[:classes] = v.split(',') }
    o.on('--home-empty', 'keep a whole import of a home module as `import M ()`') { $home_empty = true }
  end.parse!
  sites = ARGV.flat_map { |f| JSON.parse(File.read(f)) }
  sites.select! { |s| opts[:classes].include?(s['class']) } if opts[:classes]
  sites.reject! { |s| s['dir'].nil? || s['kind'] == 'other' }
  # the same file reached through several includers has several spellings
  files = sites.group_by { |s| File.expand_path(s['path'].start_with?('/') ? s['path'] : File.join(s['dir'], s['path'])) }
  changed = 0
  reports = []
  files.each do |file, ss|
    unless File.file?(file)
      reports << "#{file}: missing"
      next
    end
    c, r = trim_file(file, ss, opts[:dry_run])
    changed += 1 if c
    reports.concat(r)
  end
  puts "#{opts[:dry_run] ? 'would change' : 'changed'} #{changed} of #{files.size} files from #{sites.size} sites; #{reports.size} site(s) not applied"
  reports.each { |r| puts "  #{r}" }
else
  abort 'usage: unused.rb parse|trim ...'
end
end
