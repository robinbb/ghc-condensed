#!/usr/bin/env ruby
# frozen_string_literal: true
#
# Rewrite the unused pattern variables a measurement reported (the sites
# of -Wunused-matches before its deletion) so that each is no longer a
# named binder: the variable becomes a wildcard `_`; an as-pattern `x@p`
# loses its `x@`; a NamedFieldPuns pun `C { x }` becomes `C { x = _ }`;
# and, with --underscore-named, a variable of a testsuite source whose
# name an expectation file of the same test mentions as a word keeps its
# name behind an underscore (`_x`), so the message it is the subject of
# survives. A site whose token does not match the reported name, or whose
# shape the tool does not know, is listed for a hand edit and left alone.
#
#   ruby tools/rewrite-um.rb SITES [--dry-run] [--underscore-named]
#                                  [--prefix DIR]
#
# SITES has one site per line: `path<TAB>line<TAB>col[<TAB>name]`, the
# path repository-relative (or under --prefix) and the column as GHC
# reports it (a tab counts to the next multiple of 8). Sites of one line
# are applied right to left, so earlier columns stay valid.
require 'optparse'
require 'set'

dry = false
list = false
underscore_named = false
prefix = Dir.pwd
OptionParser.new do |o|
  o.on('--dry-run') { dry = true }
  o.on('--list') { list = true } # print each rewrite
  o.on('--underscore-named') { underscore_named = true }
  o.on('--prefix DIR') { |d| prefix = File.expand_path(d) }
end.parse!(ARGV)
sites_file = ARGV[0] or abort 'rewrite-um.rb SITES [--dry-run] [--underscore-named]'

VARID = /\A[\p{Ll}_][\p{L}\p{N}_']*#*/ # a MagicHash name ends in hashes
OPEN = { '(' => ')', '[' => ']', '{' => '}' }.freeze
CLOSE = OPEN.invert.freeze

# the string index of a GHC column (1-based; a tab jumps to the next
# multiple of 8)
def index_for_col(line, col)
  c = 1
  line.each_char.with_index do |ch, i|
    return i if c == col
    c = ch == "\t" ? ((c - 1) / 8 + 1) * 8 + 1 : c + 1
  end
  c == col ? line.length : nil
end

# the innermost unmatched opening bracket before index i of text
def enclosing_bracket(text, i)
  depth = Hash.new(0)
  j = i - 1
  while j >= 0
    ch = text[j]
    if CLOSE.key?(ch)
      depth[CLOSE[ch]] += 1
    elsif OPEN.key?(ch)
      if depth[ch].zero?
        return ch
      else
        depth[ch] -= 1
      end
    end
    j -= 1
  end
  nil
end

def expectation_mentions?(path, name)
  dir = File.dirname(path)
  base = File.basename(path).sub(/\.l?hs\z/, '')
  files = Dir.glob(File.join(dir, "#{base}.std{err,out}*"))
  return false if files.empty?

  re = /(?<![\p{L}\p{N}_'])#{Regexp.escape(name)}(?![\p{L}\p{N}_'])/
  files.any? { |f| File.read(f, encoding: 'UTF-8', invalid: :replace, undef: :replace) =~ re }
end

sites = Hash.new { |h, k| h[k] = [] }
File.readlines(sites_file, chomp: true).each do |l|
  next if l.strip.empty?

  path, ln, col, name = l.split("\t")
  path = File.expand_path(path, prefix)
  sites[path] << [ln.to_i, col.to_i, name]
end

changed = 0
edits = 0
skipped = []
kinds = Hash.new(0)
sites.each do |path, list|
  unless File.file?(path)
    skipped << "#{path}: no such file"
    next
  end
  text = File.read(path, mode: 'rb').force_encoding('UTF-8')
  text.force_encoding('BINARY') unless text.valid_encoding? # a Latin-1 fixture: bytes are columns
  varid = text.encoding == Encoding::BINARY ? /\A[a-z_][A-Za-z0-9_\x27]*#*/n : VARID
  lines = text.lines
  file_edits = 0
  list.uniq.sort_by { |ln, col, _| [ln, -col] }.each do |ln, col, name|
    line = lines[ln - 1]
    unless line
      skipped << "#{path}:#{ln}:#{col}: no such line"
      next
    end
    idx = index_for_col(line, col)
    tok = idx && line[idx..][varid]
    unless tok
      skipped << "#{path}:#{ln}:#{col}: no variable at the column (#{line.strip[0, 60]})"
      next
    end
    if name && tok != name
      skipped << "#{path}:#{ln}:#{col}: ‘#{tok}’ at the column, ‘#{name}’ reported"
      next
    end
    if tok.start_with?('_')
      skipped << "#{path}:#{ln}:#{col}: ‘#{tok}’ already begins with an underscore"
      next
    end
    after = line[(idx + tok.length)..]
    rest = after.lstrip
    # the text before the site, across lines, for the pun and bracket checks
    before_all = lines[0, ln - 1].join + line[0, idx]
    if after.start_with?('@')
      # as-pattern: drop `x@` (a spaced `x @ y` is an infix definition of @)
      line[idx, tok.length + 1] = ''
      kinds[:as_pattern] += 1
    elsif (rest.start_with?(',') || rest.start_with?('}')) &&
          before_all.rstrip.end_with?('{', ',') && enclosing_bracket(before_all, before_all.length) == '{'
      line[idx, tok.length] = "#{tok} = _"
      kinds[:pun] += 1
    elsif underscore_named && expectation_mentions?(path, tok)
      line[idx, tok.length] = "_#{tok}"
      kinds[:underscored] += 1
    else
      line[idx, tok.length] = '_'
      kinds[:wildcard] += 1
    end
    puts "#{path}:#{ln}:#{col}: #{tok} -> #{line.strip[0, 70]}" if list
    lines[ln - 1] = line
    file_edits += 1
  end
  next if file_edits.zero?

  changed += 1
  edits += file_edits
  File.write(path, lines.join) unless dry
end

puts "#{edits} sites rewritten in #{changed} files#{dry ? ' (dry run)' : ''}: " +
     kinds.map { |k, v| "#{v} #{k}" }.join(', ')
unless skipped.empty?
  puts "#{skipped.size} sites left for a hand edit:"
  skipped.each { |s| puts "  #{s}" }
end
