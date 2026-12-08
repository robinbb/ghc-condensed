#!/usr/bin/env ruby
# frozen_string_literal: true
#
# Dodgy exports in the corpus, without a build, from the export lists of
# the sources and the `exports:` section of the dist's interface files
# (`ghc --show-iface`): a `T(..)` item whose T the module's own interface
# exports with no child (DodgyExportsEmptyParent); a `module X` item
# where every import of X is qualified or empty, or where the module
# exports nothing at all (DodgyExportsNullModule); a `type ..` or
# `data ..` wildcard (DodgyExportsWildcard, listed for a hand check).
# A `T(..)` whose T the interface does not export at all is under a CPP
# branch the build did not take, and is counted, not reported.
#
#   ruby external-packages/export-scan.rb DIST [JOBS] [> report]
#
# DIST is a corpus dist (its plan.json files map a package directory to
# its build directory). The compiler is the dist's. With SCAN_DEBUG=FILE
# in the environment the sources that had no interface are listed in
# FILE (a component that was not built, a CPP branch not taken).
require 'json'
require 'open3'
require 'set'

R = File.expand_path('..', __dir__)
GHC = File.join(R, '_build-lateccs/stage1/bin/ghc')
dist, jobs = ARGV
jobs = (jobs || 24).to_i
dist = File.expand_path(dist)

# ---- interfaces: module name -> [[hi, dist-dir]] -------------------------
ifaces = Hash.new { |h, k| h[k] = [] }
Dir.glob(File.join(dist, '**', '*.hi')).each do |hi|
  next if hi.end_with?('.dyn_hi', '.p_hi')
  i = hi.rindex('/build/')
  next unless i
  pkgdir = hi[0...i]
  rel = hi[(i + 7)..].sub(/\.hi\z/, '')
  parts = rel.split('/')
  # a component's objects live in build/<comp>/<comp>-tmp/
  parts = parts[2..] if parts.size > 2 && parts[1] == "#{parts[0]}-tmp"
  next unless parts.all? { |p| p =~ /\A[A-Z][\w']*\z/ }
  ifaces[parts.join('.')] << [hi, pkgdir]
end

# ---- plans: source package dir -> dist dir -------------------------------
pkg_of = {} # realpath of pkg-src.path -> dist-dir
plans = [File.join(dist, 'cache', 'plan.json')] + Dir.glob(File.join(dist, 'projects', '*', 'cache', 'plan.json'))
plans.each do |pl|
  JSON.parse(File.read(pl))['install-plan'].each do |u|
    next unless u['type'] == 'configured' && u['style'] == 'local' && u['pkg-src']
    p = u['pkg-src']['path']
    next unless p && u['dist-dir']
    rp = (File.realpath(p) rescue p)
    (pkg_of[rp] ||= []) << u['dist-dir']
  end
end
pkg_dirs = pkg_of.keys.sort_by { |k| -k.size }

def package_dir(pkg_dirs, file)
  pkg_dirs.find { |d| file.start_with?(d + '/') }
end

# ---- export-list parsing --------------------------------------------------
def strip_comments(text)
  t = text.gsub(/\{-.*?-\}/m, ' ')
  t.gsub(/^([^"\n]*?)--(?![!#$%&*+.\/<=>?@\\^|~:]).*$/) { Regexp.last_match(1) }
end

def split_items(s)
  items = []
  depth = 0
  cur = +''
  s.each_char do |c|
    case c
    when '(' then depth += 1
    when ')' then depth -= 1
    end
    if c == ',' && depth.zero?
      items << cur
      cur = +''
    else
      cur << c
    end
  end
  items << cur
  items.map(&:strip).reject(&:empty?)
end

Header = Struct.new(:modname, :items, :cpp, :body)

def parse_header(text)
  t = strip_comments(text)
  m = t.match(/(?:\A|\n)\s*module\s+([A-Z][\w.']*)(?:\s*\{-#.*?#-\})?(.*?)\bwhere\b/m)
  return nil unless m
  modname = m[1]
  rest = m[2]
  list = rest.match(/\A\s*\((.*)\)\s*\z/m)
  return Header.new(modname, nil, false, t) unless list
  inner = list[1]
  cpp = inner.lines.any? { |l| l =~ /\A\s*#/ }
  inner = inner.lines.reject { |l| l =~ /\A\s*#/ }.join
  Header.new(modname, split_items(inner), cpp, t)
end

Item = Struct.new(:text, :kind, :head, :ns, :children)

def parse_item(raw)
  s = raw.gsub(/\{-#.*?#-\}/m, '').strip.gsub(/\s+/, ' ')
  return Item.new(raw, :module, s.split[1], nil, nil) if s =~ /\Amodule\s+\S+\z/
  return Item.new(raw, :wildcard, s, nil, nil) if s =~ /\A(type|data)\s+\.\.\z/
  ns = nil
  if s =~ /\A(pattern|type|data)\s+(.*)\z/
    ns = Regexp.last_match(1)
    s = Regexp.last_match(2)
  end
  if (m = s.match(/\A(\(\s*[^\s()]+\s*\)|[^\s(]+)\s*\((.*)\)\z/m))
    head = m[1].gsub(/[()\s]/, '')
    Item.new(raw, :with, head, ns, m[2].strip)
  else
    Item.new(raw, :single, s.gsub(/[()\s]/, ''), ns, nil)
  end
end

# imports of a module: [[name-as-referred, qualified?, empty-list?, module]]
def imports(body)
  res = []
  lines = body.lines
  i = 0
  while i < lines.size
    l = lines[i]
    if l =~ /\Aimport\b/
      stmt = +l
      j = i + 1
      while j < lines.size && lines[j] =~ /\A[ \t]/
        stmt << lines[j]
        j += 1
      end
      i = j
      s = stmt.gsub(/\s+/, ' ')
      if (m = s.match(/\Aimport (qualified )?(?:"[^"]*" )?(?:safe )?([A-Z][\w.']*)( qualified)?(?: as ([A-Z][\w.']*))?( hiding)?\s*(\(.*)?/))
        name = m[4] || m[2]
        qualified = !(m[1].nil? && m[3].nil?)
        empty = !m[5] && m[6] && m[6] =~ /\A\(\s*\)/
        res << [name, qualified, empty ? true : false, m[2]]
      end
    else
      i += 1
    end
  end
  res
end

# ---- gather files -------------------------------------------------------
ext = File.join(R, 'external-packages')
files = Dir.glob(File.join(ext, '**', '*.{hs,hsc}')).reject { |f| f.start_with?(File.join(ext, 'dist') + '/') }
files = files.map { |f| (File.realpath(f) rescue f) }.uniq
mods = []   # [file, header, hi_path]
nopkg = 0
noiface = 0
noiface_files = []
files.each do |f|
  d = package_dir(pkg_dirs, f)
  unless d
    nopkg += 1
    next
  end
  text = File.read(f, encoding: 'UTF-8', invalid: :replace, undef: :replace)
  h = parse_header(text) rescue nil
  next unless h && h.items
  cands = ifaces[h.modname].select { |_, pd| pkg_of[d].include?(pd) }
  if cands.empty?
    noiface += 1
    (noiface_files ||= []) << f
    next
  end
  hi = cands.min_by { |hp, _| hp.size }[0]
  mods << [f, h, hi]
end

# ---- show-iface where needed -------------------------------------------
needed = Set.new
mods.each do |_, h, hi|
  items = h.items.map { |raw| parse_item(raw) }
  needed << hi if items.any? { |it| it.kind == :with && it.children =~ /\A(?:type |data )?\.\.\z/ } ||
                 items.all? { |it| it.kind == :module }
end
exports_of = {}
queue = Queue.new
needed.each { |hi| queue << hi }
mutex = Mutex.new
jobs.times.map do
  Thread.new do
    loop do
      hi = begin
        queue.pop(true)
      rescue ThreadError
        nil
      end
      break unless hi
      o, _ = Open3.capture2(GHC, '--show-iface', hi)
      sec = o[/^exports:\n((?:  .*\n)*)/, 1] || ''
      ex = {}
      sec.each_line do |l|
        l = l.strip
        next if l.empty?
        name, kids = l.match(/\A(\S+?)(?:\{(.*)\})?\z/)[1..2]
        unq = ->(n) { n.sub(/\A(?:[A-Z][\w']*\.)+(?=.)/, '') }
        ex[unq.call(name)] = (kids || '').split.map { |k| unq.call(k) }
      end
      mutex.synchronize { exports_of[hi] = ex }
    end
  end
end.each(&:join)

# ---- checks ---------------------------------------------------------------
sites = Hash.new { |h, k| h[k] = [] }
unknown = 0
mods.each do |f, h, hi|
  rel = f.sub("#{R}/", '')
  items = h.items.map { |raw| parse_item(raw) }
  ex = exports_of[hi]
  imps = imports(h.body)
  if ex && !items.empty? && items.all? { |it| it.kind == :module } && ex.empty?
    sites[:null_module_iface] << "#{rel}: #{items.map(&:text).join(', ')}"
  end
  items.each do |it|
    case it.kind
    when :with
      next unless it.children =~ /\A(?:type |data )?\.\.\z/
      if it.ns == 'data' && it.head =~ /\A[A-Z:]/
        sites[:empty_parent] << "#{rel}: #{it.text.strip} (a data constructor never has children)"
        next
      end
      next unless ex
      kids = ex[it.head]
      if kids.nil?
        unknown += 1
      elsif kids.empty?
        sites[:empty_parent] << "#{rel}: #{it.text.strip}#{h.cpp ? ' [cpp]' : ''}"
      elsif it.children =~ /\Atype/ && kids.none? { |k| k =~ /\A[A-Z]/ }
        sites[:empty_parent] << "#{rel}: #{it.text.strip} (no child in the type namespace)"
      elsif it.children =~ /\Adata/ && kids.none? { |k| k =~ /\A[a-z_:(]/ || k =~ /\A[A-Z]/ }
        sites[:empty_parent] << "#{rel}: #{it.text.strip} (no child in the data namespace)"
      end
    when :module
      next if it.head == h.modname
      mine = imps.select { |n, _, _| n == it.head }
      next if mine.empty?
      # a qualified alias still re-exports the names another import of
      # the same module brings into scope unqualified (purescript's
      # CodeGen.JS imports CoreImp.AST both ways and exports `module AST`)
      also_unqualified = imps.any? { |n, q, _| !q && mine.any? { |_, _, _, m| m == n } }
      if mine.all? { |_, q, _| q } && !also_unqualified
        sites[:null_module] << "#{rel}: #{it.text.strip} (imported qualified only)"
      elsif mine.all? { |_, _, e| e }
        sites[:null_module] << "#{rel}: #{it.text.strip} (imported with an empty list)"
      end
    when :wildcard
      sites[:wildcard] << "#{rel}: #{it.text.strip}"
    end
  end
end

puts "files #{files.size}; outside any built package #{nopkg}; with an export list and an interface #{mods.size}; without an interface #{noiface}; interfaces read #{exports_of.size}; T(..) heads the interface lacks (CPP) #{unknown}"
if ENV['SCAN_DEBUG']
  File.write(ENV['SCAN_DEBUG'], noiface_files.map { |f| f.sub("#{R}/", '') }.sort.join("\n") + "\n")
end
sites.sort.each do |kind, list|
  puts "\n== #{kind} (#{list.size})"
  list.sort.each { |l| puts l }
end
