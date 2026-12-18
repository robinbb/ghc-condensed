#!/usr/bin/env ruby
# frozen_string_literal: true
#
# Renames the binders a -Wname-shadowing site list names, with every use of
# each, from the identifier dumps HieNames writes: a binding that hides
# another of the same name takes a fresh name (the old one primed or doubly
# primed, before any trailing #, else numbered: `s1`, `s2`, ...; one the
# enclosing top-level declaration, a top-level definition, an import line
# or this pass does not already use), and so does every occurrence of the
# same Name in the same HIE file. Shadowing is an error, so a fresh name
# that captures an outer binding in scope cannot pass silently: the next
# build reports it. A record pun (`C {x}`, a field and a binder at one
# span) becomes `C {x = x'}`, an infix use `` `f` `` becomes `` `f'` ``.
# A generated lexer's positions can be a few lines off (alex's LINE
# pragmas): a Name whose occurrences all read right under one line delta
# is renamed there.
#
#   rename.rb SITES DUMP... [--dry]
#
# SITES: path<TAB>line<TAB>col<TAB>name per site (absolute paths). DUMP:
# HieNames output whose source and span-file columns were made absolute; a
# Name is identified by its HIE file and its key. A site whose binder is
# not in the dumps, an operator, or a Name with an occurrence whose text
# is not the name (an implicit binder: a `{..}` wildcard's) is listed on
# stderr as `hand` and left alone. Writes the renames to stdout (path,
# line, col, old, new, occurrences), and lists `cpp` for a renamed Name in
# a file with a conditional between its first and last occurrence that
# mentions the old name, since an inactive branch has no HIE occurrences.
# HIE files leave some occurrences out: run unrecorded.rb after. In a file
# CPP processes, a new prime before a macro on the same line stops the
# macro's expansion (traditional CPP reads a lone prime as a character
# literal): check such lines.
require 'set'

dry = ARGV.delete('--dry')
sites_file, *dumps = ARGV
abort 'rename.rb SITES DUMP... [--dry]' unless sites_file && !dumps.empty?

Row = Struct.new(:hie, :src, :key, :occ, :l, :c, :el, :ec, :ctx, :file)
by_file = Hash.new { |h, k| h[k] = [] }
dumps.each do |d|
  File.foreach(d) do |line|
    hie, src, key, occ, l, c, el, ec, ctx, file = line.chomp.split("\t", -1)
    next unless file && !file.empty?
    by_file[file] << Row.new(hie, src, key, occ, l.to_i, c.to_i, el.to_i, ec.to_i, ctx.split(','), file)
  end
end

sites = Hash.new { |h, k| h[k] = [] }
File.foreach(sites_file) do |line|
  path, l, c, name = line.chomp.split("\t")
  sites[path] << [l.to_i, c.to_i, name]
end

IDENT = /[A-Za-z_][A-Za-z0-9_']*#*/
SYM = /\A[^A-Za-z_]/

sites.each do |path, list|
  rows = by_file[path]
  unless File.file?(path)
    list.each { |l, c, n| warn "hand\t#{path}\t#{l}\t#{c}\t#{n}\tno file" }
    next
  end
  text = File.read(path, encoding: "UTF-8")
  # a file that is not UTF-8 is read byte for byte, so that it is written back
  # unchanged but for the renames
  text.force_encoding("ISO-8859-1") unless text.valid_encoding?
  lines = text.lines
  # top-level declarations start at a line beginning with neither a space,
  # a comment nor a CPP directive; their first names, and every name of the
  # import lines, are never fresh
  # a literate file's bird tracks are indentation
  bare = path.end_with?(".lhs") ? lines.map { |l| l.sub(/\A>/, " ") } : lines
  starts = (1..lines.size).select { |k| bare[k - 1] =~ /\A[^\s#]/ && bare[k - 1] !~ /\A(--|\{-|-\})/ }
  starts = [1] + starts unless starts.first == 1
  top = Set.new
  in_import = false
  lines.each_with_index do |ln, i|
    in_import = true if ln =~ /\Aimport\b/
    in_import = false if in_import && starts.include?(i + 1) && ln !~ /\Aimport\b/
    top.merge(ln.scan(IDENT)) if in_import
    top << ln[IDENT] if starts.include?(i + 1) && ln =~ /\A[a-z_]/
  end
  region = lambda do |lo, hi|
    a = starts.select { |k| k <= lo }.max || 1
    b = (starts.find { |k| k > hi } || (lines.size + 1)) - 1
    [a, b]
  end
  assigned = Hash.new { |h, k| h[k] = Set.new }
  fields = rows.select { |r| r.ctx.include?('field') }.map { |r| [r.l, r.c, r.el, r.ec] }.to_set
  edits = Hash.new { |h, k| h[k] = [] } # line => [[col, endcol, replacement]]
  done = Set.new
  list.uniq.each do |l, c, name|
    b = rows.find { |r| r.l == l && r.c == c && r.occ == name && (r.ctx & %w[bind tybind]).any? }
    unless b
      warn "hand\t#{path}\t#{l}\t#{c}\t#{name}\tno binder at the site"
      next
    end
    id = [b.hie, b.key]
    next if done.include?(id)
    done << id
    if name =~ SYM
      warn "hand\t#{path}\t#{l}\t#{c}\t#{name}\toperator"
      next
    end
    occs = rows.select { |r| r.hie == b.hie && r.key == b.key }.uniq { |r| [r.l, r.c, r.el, r.ec] }
    # a generated lexer's LINE pragmas can be a few lines off (alex): the
    # positions of a Name then all read right under one line delta
    ok = ->(r, d) { t = lines[r.l + d - 1].to_s[(r.c - 1)...(r.ec - 1)]; r.l + d >= 1 && (t == name || t == "`#{name}`") }
    delta = [0, *(1..6).flat_map { |d| [d, -d] }].find { |d| occs.all? { |r| r.l == r.el && ok.(r, d) } }
    text_at = ->(r) { lines[r.l + delta - 1].to_s[(r.c - 1)...(r.ec - 1)] }
    bad = delta ? nil : occs.find { |r| r.l != r.el || !ok.(r, 0) }
    if bad
      warn "hand\t#{path}\t#{l}\t#{c}\t#{name}\toccurrence #{bad.l}:#{bad.c}-#{bad.el}:#{bad.ec} reads #{lines[bad.l - 1].to_s[(bad.c - 1)...(bad.ec - 1)].inspect}"
      next
    end
    ra, rb = region.(*occs.map { |o| o.l + delta }.minmax)
    taken = Set.new(lines[(ra - 1)..(rb - 1)].join.scan(IDENT)) | top | assigned[ra]
    stem, hashes = name.match(/\A(.*?)(#*)\z/).captures
    root = stem.sub(/['0-9]+\z/, '')
    root = stem if root.empty?
    fresh = ["#{stem}'", "#{stem}''", *(1..200).map { |k| "#{root}#{k}" }]
            .map { |x| "#{x}#{hashes}" }.find { |x| !taken.include?(x) }
    assigned[ra] << fresh
    occs.each do |r|
      rep = if fields.include?([r.l, r.c, r.el, r.ec]) then "#{name} = #{fresh}"
            elsif text_at.(r) == "`#{name}`" then "`#{fresh}`"
            else fresh
            end
      edits[r.l + delta] << [r.c, r.ec, rep]
    end
    lo, hi = occs.map { |r| r.l + delta }.minmax
    cpp = (lo..hi).any? { |k| lines[k - 1] =~ /\A\s*#\s*(if|ifdef|ifndef|elif|else)\b/ } &&
          (lo..hi).any? { |k| lines[k - 1] !~ /\A\s*#/ && lines[k - 1] =~ /(?<![A-Za-z0-9_'])#{Regexp.escape(name)}(?![A-Za-z0-9_'#])/ && occs.none? { |r| r.l + delta == k } }
    warn "cpp\t#{path}\t#{l}\t#{c}\t#{name}\t#{lo}-#{hi}" if cpp
    puts [path, l, c, name, fresh, occs.size].join("\t")
  end
  next if dry || edits.empty?

  edits.each do |k, es|
    s = lines[k - 1].dup
    es.uniq.sort_by { |c, _, _| -c }.each { |c, ec, rep| s[(c - 1)...(ec - 1)] = rep }
    lines[k - 1] = s
  end
  File.binwrite(path, lines.join)
end
