#!/usr/bin/env ruby
# frozen_string_literal: true
# Rewrite the corpus's remaining head/tail/init/last sites textually:
# import items and hiding entries of the list modules go, a bare or
# alias-qualified use becomes the parenthesised total function over
# Data.List.NonEmpty, the NE import and the Prelude names it needs are
# added. --dry reports without writing. Reports what needs a hand: a
# name the file binds itself, one another import provides, a re-export,
# a file with no Prelude list to extend.
require 'set'
# Its site lists and logs live in the scratch directory
S = File.expand_path('../../_build-work/xp-text-fix', __dir__)
DRY = ARGV.include?('--dry')
NAMES = %w[head tail init last].freeze
LISTMODS = /\A(Prelude|Prelude\.Compat|Data\.List|GHC\.List|GHC\.OldList|GHC\.Internal\.List|GHC\.Internal\.Data\.List|Data\.OldList)\z/
REEXPORTERS = 'Prelude\.Compat|Distribution\.(Client\.)?Compat\.Prelude|(Assistant|Annex|Command|Git|Utility|Remote|Backend|Config|Logs|Types|Messages|Database|P2P|CmdLine)\.Common|Common|Utility\.PartialPrelude'
PRELUDE_LIKE = { 'maybe' => /\A(Prelude|Data\.Maybe|GHC\.Internal\.Data\.Maybe|#{REEXPORTERS})\z/, 'error' => /\A(Prelude|GHC\.Err|GHC\.Base|GHC\.Internal\.Err|#{REEXPORTERS})\z/, '(.)' => /\A(Prelude|Data\.Function|GHC\.Base|GHC\.Internal\.Base|#{REEXPORTERS})\z/ }.freeze
SYM = '!#$%&*+./<=>?@\\\\^|~:-'
def mask(code)
  m = code.dup
  m.gsub!(/\{-.*?-\}/m) { |c| c.gsub(/[^\n]/, ' ') }
  m.gsub!(/"(?:[^"\\\n]|\\.)*"/) { |c| ' ' * c.length }
  m.gsub!(/(?<![\w'])'(?:[^'\\\n]|\\[^\n'][^'\n]*?)'/) { |c| ' ' * c.length }
  m.gsub!(/(?<![#{SYM}])--+(?![#{SYM}]).*$/) { |c| ' ' * c.length }
  m
end
def replacement(name, alias_ne)
  "(maybe (error \"#{name}: empty list\") #{alias_ne}.#{name} . #{alias_ne}.nonEmpty)"
end
def drop_items(list, names)
  l = list.dup
  names.each do |n|
    l.sub!(/(?<![.\w'#])#{n}(?![\w'#])[ \t]*,[ \t]*/, '') ||
      l.sub!(/,[ \t]*\n?[ \t]*#{n}(?![\w'#])/, '') ||
      l.sub!(/\(\s*#{n}\s*\)/, '()')
  end
  l.gsub(/\n[ \t]*(?=\n)/, '')
end
paths = File.readlines("#{S}/corpus-paths.txt", chomp: true).map { |p| File.join('external-packages', p) }
files = `rg --files #{paths.map { |p| "'#{p}'" }.join(' ')} -g '*.hs' -g '*.lhs' -g '*.hsc' -g '*.x' -g '*.y' 2>/dev/null`.split("\n")
stats = Hash.new(0)
hand = Hash.new { |h, k| h[k] = [] }
log = []
touched = []
files.sort.each do |f|
  next if f.include?('/dead/')
  raw = File.binread(f)
  stats[:non_utf8] += 1 unless raw.dup.force_encoding('UTF-8').valid_encoding?
  bird = f.end_with?('.lhs') && raw.lines.any? { |l| l.start_with?('>') }
  code = bird ? raw.lines.map { |l| l.start_with?('>') ? ' ' + l[1..] : l.gsub(/[^\n]/, ' ') }.join : raw
  m = mask(code)
  pre = bird ? ' ?' : ''
  prefix = bird ? '> ' : ''
  imp = /^#{pre}import\s+(?<q1>qualified\s+)?(?<mod>[A-Z][\w.]*)(?<q2>\s+qualified)?(?:\s+as\s+(?<as>[A-Z][\w.]*))?(?<hiding>\s+hiding)?[ \t]*(?:\n[ \t]+)?(?<list>\((?:[^()]|\g<list>)*\))?/
  decls = []
  m.to_enum(:scan, imp).each do
    md = Regexp.last_match
    decls << { s: md.begin(0), e: md.end(0), q: !(md[:q1].nil? && md[:q2].nil?), mod: md[:mod], as: md[:as], hiding: !md[:hiding].nil?, list: md[:list], ls: (md[:list] ? md.begin(:list) : nil) }
  end
  next if decls.empty?
  exports = m[/^#{pre}module\s+[A-Z][\w.]*\s*(?<list>\((?:[^()]|\g<list>)*\))\s*where/, :list]
  tok = /(?<![.\w'#])(#{NAMES.join('|')})(?![\w'#])/
  # names each list-module import brings in unqualified, and those other imports provide
  listed = Hash.new { |h, k| h[k] = [] }   # name => decls (items)
  hidden = Hash.new { |h, k| h[k] = [] }   # name => decls (hiding)
  whole_prelude = false
  other = Set.new
  prov = {}
  quals = []                               # [alias, names or nil]
  decls.each do |d|
    names_in = d[:list] ? d[:list].scan(tok).flatten.uniq : nil
    if d[:mod] =~ LISTMODS
      if d[:q]
        quals << [d[:as] || d[:mod], d[:hiding] ? nil : names_in]
      elsif d[:hiding]
        (names_in || []).each { |n| hidden[n] << d }
        whole_prelude = true if d[:mod] == 'Prelude'
      elsif d[:list]
        names_in.each { |n| listed[n] << d }
      else
        whole_prelude = true
      end
    elsif !d[:q] && names_in
      names_in.each { |n| other << n; prov[n] ||= d[:mod] }
    elsif !d[:q] && d[:list].nil?
      provided = if d[:mod] =~ /\A(Data\.(Text|Text\.Lazy|ByteString|ByteString\.Char8|ByteString\.Lazy|ByteString\.Lazy\.Char8|List\.NonEmpty|Vector|Vector\.(Unboxed|Storable|Primitive|Generic|Strict))|Protolude|Relude|ClassyPrelude|BasicPrelude|Universum)\z/
                   NAMES
                 elsif d[:mod] =~ /\AData\.Vector(\.\w+)*\.Mutable\z/
                   %w[init tail]
                 else
                   []
                 end
      provided.each { |n| other << n; prov[n] ||= d[:mod] + ' (whole)' }
    end
  end
  candidates = (listed.keys + (whole_prelude ? NAMES : [])).uniq - hidden.keys
  next if candidates.empty? && hidden.empty? && quals.empty?
  rel = f.sub('external-packages/', '')
  # binders and local definitions
  binder = Set.new
  bline = {}
  mb = m.dup
  decls.each { |d| mb[d[:s]...d[:e]] = mb[d[:s]...d[:e]].gsub(/[^\n]/, ' ') }
  if exports
    xs = m.index(exports)
    mb[xs...(xs + exports.length)] = exports.gsub(/[^\n]/, ' ')
  end
  mb.each_line do |l|
    NAMES.each do |n|
      next unless l =~ /(?<![.\w'#])#{n}(?![\w'#])/
      if l =~ /^#{pre}\s*#{n}\s*(::|=[^=]|:(?!:)|\s+[\w(\[_~!][^=]*=[^=])/ || l =~ /\\\s*#{n}\b/ || l =~ /\b#{n}\s*<-/ || l =~ /[(,]\s*#{n}\s*[,)]/ || l =~ /\b#{n}\s*@|@#{n}\b/ || l =~ /\{[^}]*\b#{n}\s*(::|=[^=])/ || l =~ /^#{pre}\s*(where|let)\s+#{n}\b/ || l =~ /^#{pre}\s*[\w',]+(\s*,\s*[\w']+)*\s*,\s*#{n}\s*(,[\w', ]*)?\s*::/ || l =~ /^#{pre}\s*#{n}\s*,[\w', ]*::/
        binder << n
        bline[n] ||= l.strip[0, 70]
      end
    end
  end
  if exports
    ex = exports.scan(tok).flatten.uniq
    ex.each { |n| hand['export'] << "#{rel}: #{n}" }
  end
  edits = []
  used_ne = false
  # decl rewrites: items and hiding entries
  decls.each do |d|
    next unless d[:mod] =~ LISTMODS && d[:list] && !d[:q]
    names_in = d[:list].scan(tok).flatten.uniq
    next if names_in.empty?
    newlist = drop_items(d[:list], names_in)
    if newlist =~ /\A\(\s*\)\z/
      if d[:hiding]
        edits << [d[:s] + m[d[:s]...d[:ls]].rindex(/\s+hiding/), d[:e], '']
        stats[:hiding_dropped] += names_in.size
      else
        e = d[:e]
        e += 1 if raw[e] == "\n"
        edits << [d[:s], e, '']
        stats[:decl_removed] += 1
        stats[:items_dropped] += names_in.size
      end
    else
      edits << [d[:ls], d[:e], newlist]
      stats[d[:hiding] ? :hiding_dropped : :items_dropped] += names_in.size
    end
  end
  # uses
  decl_spans = decls.map { |d| d[:s]...d[:e] }
  exp_span = exports ? (m.index(exports)...(m.index(exports) + exports.length)) : nil
  outside = ->(pos) { decl_spans.none? { |r| r.cover?(pos) } && !(exp_span && exp_span.cover?(pos)) }
  ne_alias = decls.find { |d| d[:mod] == 'Data.List.NonEmpty' && d[:q] }&.then { |d| d[:as] || d[:mod] } || 'NE'
  candidates.each do |n|
    if binder.include?(n)
      hand['binder'] << "#{rel}: #{n} | #{bline[n]}"
      next
    end
    if other.include?(n)
      hand['provider'] << "#{rel}: #{n} | #{prov[n]}"
      next
    end
    m.to_enum(:scan, /(?<![.\w'#])#{n}(?![\w'#])/).each do
      md = Regexp.last_match
      next unless outside.(md.begin(0))
      edits << [md.begin(0), md.end(0), replacement(n, ne_alias)]
      stats["use_#{n}"] += 1
      used_ne = true
      log << "#{rel}:#{m[0...md.begin(0)].count("\n") + 1}: #{n}: #{code.lines[m[0...md.begin(0)].count("\n")].strip[0, 80]}"
    end
  end
  quals.each do |al, names_in|
    (names_in || NAMES).each do |n|
      m.to_enum(:scan, /(?<![\w.'])#{Regexp.escape(al)}\.#{n}(?![\w'#])/).each do
        md = Regexp.last_match
        next unless outside.(md.begin(0))
        edits << [md.begin(0), md.end(0), replacement(n, ne_alias)]
        stats["qual_#{n}"] += 1
        used_ne = true
        log << "#{rel}:#{m[0...md.begin(0)].count("\n") + 1}: #{al}.#{n}: #{code.lines[m[0...md.begin(0)].count("\n")].strip[0, 80]}"
      end
    end
    # a qualified list import of only the four becomes empty: drop it
    if names_in && !names_in.empty? && (names_in - NAMES).empty?
      d = decls.find { |x| (x[:as] || x[:mod]) == al && x[:q] && x[:list] }
      newlist = drop_items(d[:list], names_in & NAMES)
      if newlist =~ /\A\(\s*\)\z/
        e = d[:e]
        e += 1 if raw[e] == "\n"
        edits << [d[:s], e, '']
        stats[:decl_removed] += 1
      else
        edits << [d[:ls], d[:e], newlist]
      end
    end
  end
  next if edits.empty?
  if used_ne
    unless decls.any? { |d| d[:mod] == 'Data.List.NonEmpty' && d[:q] }
      first = decls.first
      at = m.index("\n", first[:e]) || m.length
      edits << [at + 1, at + 1, "#{prefix}import qualified Data.List.NonEmpty as NE\n"]
      stats[:ne_added] += 1
    end
    need = PRELUDE_LIKE.keys.reject do |nm|
      pat = nm == '(.)' ? /\(\s*\.\s*\)/ : /(?<![.\w'#])#{nm}(?![\w'#])/
      decls.any? { |d| !d[:q] && ((d[:list].nil? && d[:mod] =~ PRELUDE_LIKE[nm]) || (d[:hiding] && d[:mod] =~ PRELUDE_LIKE[nm] && d[:list] !~ pat) || (!d[:hiding] && d[:list] && d[:list] =~ pat)) }
    end
    unless need.empty?
      pl = decls.find { |d| d[:mod] == 'Prelude' && !d[:q] && !d[:hiding] && d[:list] }
      if pl
        ed = edits.find { |e| e[0] == pl[:ls] && e[1] == pl[:e] }
        cur = ed ? ed[2] : pl[:list]
        newl = cur.sub(/\)\s*\z/) { |c| (cur =~ /\(\s*\)\z/ ? '' : ', ') + need.join(', ') + c }
        newl = '(' + need.join(', ') + ')' if cur =~ /\A\(\s*\)\z/
        if ed then ed[2] = newl else edits << [pl[:ls], pl[:e], newl] end
        stats[:prelude_extended] += 1
      else
        hand['no-prelude-list'] << "#{rel}: #{need.join(' ')}"
next
      end
    end
  end
  out = raw.dup
  edits.sort_by { |e| [-e[0], -e[1]] }.each { |s, e, r| out[s...e] = r }
  touched << rel
  File.binwrite(f, out) unless DRY
end
puts "files touched: #{touched.size}"
stats.sort_by { |k, _| k.to_s }.each { |k, v| puts "  #{k}: #{v}" }
hand.each { |k, v| puts "HAND #{k} (#{v.size}):"; puts v.map { |x| '  ' + x } }
File.write("#{S}/fix-xp-log.txt", log.join("\n") + "\n")
File.write("#{S}/fix-xp-touched.txt", touched.join("\n") + "\n")
