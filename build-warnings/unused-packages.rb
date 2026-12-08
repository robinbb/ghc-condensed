#!/usr/bin/env ruby
# frozen_string_literal: true

# The unused-package report: every GHC-42258 diagnostic in the given logs
# (the packages a -package or -package-id flag named that no module of the
# home unit imported), grouped by that home unit, so that a component
# allowed to warn (-Wwarn=unused-packages, where the default is an error)
# can be investigated afterwards. warnings.rb never sees these, since
# they carry no source location.
#
#   ruby build-warnings/unused-packages.rb LOG... \
#       > build-warnings/unused-packages.md
#
# LOG is a Hadrian build log, a corpus log under
# external-packages/dist/<digest>/logs/, or any file holding the
# compiler's output; a directory stands for every *.log in it. The
# compiler names the home unit in the message (the second line, since
# 2026-12-08), which is what makes a log of parallel builds attributable;
# a block without it is attributed to the package a test-<pkg>.log is
# about, else left unattributed with its log and line. Identical blocks
# (unit, severity, packages) are reported once with their count, since a
# test log repeats the build's.

Block = Struct.new(:unit, :severity, :packages, :log, :line) do
  def key = [unit, severity, packages]
end

# A parallel build interleaves jobs, so another job's output may prefix
# the header line or sit between a block's lines: the parts are found
# anywhere on a line, and a block ends at the first blank line after
# its first entry, or after 60 lines.
HEADER = /<no location info>: (?<sev>warning|error): \[GHC-42258\]/
UNIT = /but were not needed for compilation of \W(?<unit>[^\u2019'’]+)\W:/
ENTRY = /- (?<pkg>\S+) \(exposed by flag (?<flag>[^)]+)\)\s*\z/

def blocks(log)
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
    base = File.basename(log)
    unit ||= base[/\Atest-(.+?)(?:-\d+)?\.log\z/, 1]&.then do |p|
      "#{p} (from the log name)"
    end
    found << Block.new(unit, m[:sev], packages.sort, base, i + 1)
  end
  found
end

def wrap(text, width = 76, indent = '  ')
  words = text.split
  lines = []
  cur = +''
  words.each do |w|
    if cur.empty?
      cur = w.dup
    elsif cur.length + 1 + w.length <= width
      cur << ' ' << w
    else
      lines << cur
      cur = indent + w
    end
  end
  lines << cur unless cur.empty?
  lines.join("\n")
end

logs = ARGV.flat_map { |a| File.directory?(a) ? Dir.glob(File.join(a, '*.log')).sort : [a] }
if logs.empty?
  warn "usage: #{$PROGRAM_NAME} LOG..."
  exit 2
end
all = logs.flat_map { |l| blocks(l) }
groups = all.group_by(&:key).values
by_unit = groups.group_by { |g| g.first.unit || 'unattributed' }

date = Time.now.utc.strftime('%Y-%m-%d')
puts '# Unused packages'
puts
puts wrap("Generated #{date} by build-warnings/unused-packages.rb from " \
          "#{logs.size} log#{'s' if logs.size != 1}: #{all.size} " \
          "diagnostic#{'s' if all.size != 1}, #{groups.size} distinct, " \
          "#{by_unit.size} unit#{'s' if by_unit.size != 1}. A unit is the " \
          "home unit the message names (cabal's unit id for a component, " \
          "Hadrian's for a stage-1 package, `main` for a plain " \
          "compilation); each entry is the packages its flags named that " \
          "no module of the unit imports, with the flag, the severity and " \
          "the first log and line.", 76, '')
by_unit.keys.sort.each do |unit|
  puts
  puts "## #{unit}"
  puts
  by_unit[unit].sort_by { |g| g.first.packages.map(&:first) }.each do |g|
    b = g.first
    pkgs = b.packages.map { |p, f| "`#{p}` (`#{f}`)" }.join(', ')
    where = "#{b.log}:#{b.line}#{" and #{g.size - 1} more" if g.size > 1}"
    puts wrap("- #{pkgs}: #{b.severity}; #{where}.")
  end
end
