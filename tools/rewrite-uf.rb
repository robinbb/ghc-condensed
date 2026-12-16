#!/usr/bin/env ruby
# frozen_string_literal: true
#
# Delete the unused explicit forall binders a measurement reported (the
# sites of -Wunused-foralls before its deletion): the binder `a`,
# `(a :: k)`, `{a}` or `{a :: k}` leaves its telescope with one adjacent
# blank, and a telescope left empty (`forall .`, `∀ .`) goes with its dot
# and the blank after it; a whitespace-only line left behind goes too. A
# binder of a visible telescope (`forall a -> t`) is not rewritten, since
# dropping it changes the arity (in a kind, `forall (a :: k) -> t` is
# `k -> t`; in the type of a term the quantifier has no equivalent): the
# site is listed for a hand edit, as is a site whose token does not match
# the reported name.
#
#   ruby tools/rewrite-uf.rb SITES [--dry-run] [--list] [--prefix DIR]
#
# SITES has one site per line: `path<TAB>line<TAB>col<TAB>name`, the path
# repository-relative (or under --prefix), the column as GHC reports it
# (a tab counts to the next multiple of 8). Sites are applied last first
# (by line, then by column), so earlier positions stay valid.
require 'optparse'

dry = false
list = false
prefix = Dir.pwd
OptionParser.new do |o|
  o.on('--dry-run') { dry = true }
  o.on('--list') { list = true }
  o.on('--prefix DIR') { |d| prefix = File.expand_path(d) }
end.parse!(ARGV)
sites_file = ARGV[0] or abort 'rewrite-uf.rb SITES [--dry-run] [--list] [--prefix DIR]'

VARID = /\A[\p{Ll}_][\p{L}\p{N}_']*/
FORALL = /(?:\bforall\b|∀)/

def index_for_col(line, col)
  c = 1
  line.each_char.with_index do |ch, i|
    return i if c == col
    c = ch == "\t" ? ((c - 1) / 8 + 1) * 8 + 1 : c + 1
  end
  c == col ? line.length : nil
end

# [end index (exclusive), name] of the binder starting at i, or nil
def binder_at(text, i)
  case text[i]
  when '(', '{'
    close = text[i] == '(' ? ')' : '}'
    depth = 0
    j = i
    while j < text.length
      depth += 1 if text[j] == '(' || text[j] == '{'
      depth -= 1 if text[j] == ')' || text[j] == '}'
      break if depth.zero?
      j += 1
    end
    return nil unless text[j] == close
    inner = text[(i + 1)..(j - 1)].strip
    name = inner[VARID] or return nil
    [j + 1, name]
  else
    name = text[i..][VARID] or return nil
    [i + name.length, name]
  end
end

# the telescope around index i: [forall start, marker start, marker end,
# visible?], or nil when no forall precedes the binder on the same
# telescope (a type family equation's binders, say)
def telescope(text, i)
  k = i
  loop do
    k = text.rindex(FORALL, k - 1) or return nil
    # the telescope's end marker: the first `.` or `->`/`→` at depth 0
    # after the forall; a forall whose marker precedes the binder (a
    # nested one in an earlier binder's kind) is not this binder's
    depth = 0
    j = k + (text[k] == '∀' ? 1 : 6)
    found = nil
    while j < text.length
      ch = text[j]
      if ch == '(' || ch == '{' || ch == '['
        depth += 1
      elsif ch == ')' || ch == '}' || ch == ']'
        depth -= 1
        break if depth.negative?
      elsif depth.zero?
        if ch == '.'
          found = [k, j, j + 1, false]
        elsif text[j, 2] == '->'
          found = [k, j, j + 2, true]
        elsif ch == '→'
          found = [k, j, j + 1, true]
        elsif text[j, 2] == '::' || ch == '=' && text[j, 2] != '=>'
          break # ran out of the telescope
        end
        break if found
      end
      j += 1
    end
    return found if found && found[1] > i
    return nil if k.zero?
  end
end

sites = Hash.new { |h, k| h[k] = [] }
File.readlines(sites_file, chomp: true).each do |l|
  next if l.strip.empty?
  path, ln, col, name = l.split("\t")
  sites[File.expand_path(path, prefix)] << [ln.to_i, col.to_i, name]
end

edits = 0
files = 0
skipped = []
sites.each do |path, lst|
  unless File.file?(path)
    skipped << "#{path}: no such file"
    next
  end
  text = File.read(path, mode: 'rb').force_encoding('UTF-8')
  lines = text.lines
  offsets = [0]
  lines.each { |l| offsets << offsets.last + l.bytesize }
  changed = false
  lst.uniq.sort_by { |ln, col, _| [-ln, -col] }.each do |ln, col, name|
    line = lines[ln - 1]
    unless line
      skipped << "#{path}:#{ln}:#{col}: no such line"
      next
    end
    idx = index_for_col(line, col)
    unless idx
      skipped << "#{path}:#{ln}:#{col}: no such column"
      next
    end
    # byte offset in text -> character index: work on the text as characters
    start = text[0, 0].length # placeholder to keep the structure simple
    start = lines[0, ln - 1].sum(&:length) + idx
    bend, tok = binder_at(text, start)
    unless bend
      skipped << "#{path}:#{ln}:#{col}: no binder at the column (#{line.strip[0, 70]})"
      next
    end
    if name && tok != name
      skipped << "#{path}:#{ln}:#{col}: ‘#{tok}’ at the column, ‘#{name}’ reported"
      next
    end
    tele = telescope(text, start)
    unless tele
      skipped << "#{path}:#{ln}:#{col}: no forall telescope found (#{line.strip[0, 70]})"
      next
    end
    fstart, mstart, mend, visible = tele
    if visible
      skipped << "#{path}:#{ln}:#{col}: visible telescope, by hand (#{line.strip[0, 70]})"
      next
    end
    # delete the binder with the blank before it (or after it, for the first binder)
    del_start = start
    del_end = bend
    if text[del_start - 1] =~ /[ \t]/ && del_start - 1 > fstart
      del_start -= 1
    elsif text[del_end] =~ /[ \t]/
      del_end += 1
    end
    rest = text[fstart...mstart].dup
    rel_s = del_start - fstart
    rel_e = del_end - fstart
    rest[rel_s...rel_e] = ''
    rest_body = rest.sub(FORALL, '')
    if rest_body.strip.empty?
      # the telescope is empty: drop `forall ... .` and the blank after it
      e = mend
      e += 1 while text[e] =~ /[ \t]/
      s = fstart
      text[s...e] = ''
      puts "#{path.sub(prefix + '/', '')}:#{ln}:#{col}: dropped ‘#{tok}’ and its forall" if list
    else
      text[del_start...del_end] = ''
      puts "#{path.sub(prefix + '/', '')}:#{ln}:#{col}: dropped ‘#{tok}’" if list
    end
    lines = text.lines
    changed = true
    edits += 1
  end
  next unless changed
  # a line left blank by a dropped forall (`(x :: a).` alone on its line) goes
  text = text.lines.reject { |l| l.match?(/\A[ \t]+\n\z/) && !lines.include?(l) }.join
  File.write(path, text, mode: 'wb') unless dry
  files += 1
end
puts "#{edits} edits in #{files} files#{dry ? ' (dry run)' : ''}"
puts "#{skipped.size} skipped:" unless skipped.empty?
skipped.each { |s| puts "  #{s}" }
