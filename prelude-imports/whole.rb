#!/usr/bin/env ruby
# frozen_string_literal: true

# Imports the Prelude whole, in place of listed imports of names that it
# exports too: the reverse of imports.rb.
#
#   ruby prelude-imports/whole.rb convert [--dry-run] [--json OUT] PATH...
#   ruby prelude-imports/whole.rb hide [--dry-run] --root DIR LOG...
#
# `convert` edits every source under the paths that lists a name of the
# Prelude: the names homes.txt gives for the importing module (the same
# entity, never just the same name) leave the lists, an import left without
# items goes, and `import Prelude` takes the place of the first of them. An
# existing `import Prelude hiding (..)` stays, and a name it hides stays in
# the other lists. A file that is left alone is reported with the reason.
#
# `hide` reads the compiler's output for the converted files and adds the
# names that clash to a `hiding` clause: a local binding that shadows the
# Prelude's (GHC-63397) and an ambiguous occurrence (GHC-87543). The code is
# never changed. The imports the whole Prelude makes redundant (GHC-66111,
# GHC-38856) are unused.rb's work.
require 'etc'
require 'json'
require 'optparse'
require 'set'
require_relative 'lib/haskell'
require_relative 'lib/homes'
require_relative 'lib/source'
require_relative 'lib/format'

ROOT = File.expand_path('..', __dir__)

module PreludeImports
  # The conversion of one file.
  class Whole
    # Classes a home module exports with children the Prelude leaves out,
    # so that `C(..)` from there is not the Prelude's `C(..)`.
    PARTIAL = %w[Foldable Semigroup Read].freeze
    Decl = Struct.new(:first, :last, :mod, :kind, :items, :plain, :indent, :depth, keyword_init: true)

    def self.homes = @homes ||= Homes.load

    # name => modules exporting the Prelude's entity, for parents and children
    def self.table
      @table ||= homes.entities.each_with_object({}) do |e, h|
        (h[[e.parent, e.child]] ||= Set.new).merge(e.homes.map(&:first))
      end
    end

    def self.parents = @parents ||= homes.entities.select { |e| e.child.nil? }.to_h { |e| [e.parent, true] }

    def self.parent_by_child = @parent_by_child ||= homes.entities.select(&:child).to_h { |e| [e.child, e.parent] }

    def self.home_modules = @home_modules ||= homes.entities.flat_map { |e| e.homes.map(&:first) }.to_set

    # The corpus modules whose package had turned the implicit Prelude off:
    # they mostly have a prelude of their own.
    def self.own_prelude?(path)
      @off ||= begin
        l = File.join(ROOT, 'external-packages/no-implicit-prelude.txt')
        File.readlines(l, chomp: true).reject { |g| g.empty? || g.start_with?('#') }.partition { |g| !g.match?(/[*?\[]/) }
      end
      f = path.delete_prefix("#{ROOT}/")
      return false unless f.start_with?('external-packages/')

      (@off_exact ||= @off[0].to_set).include?(f) || @off[1].any? { |g| File.fnmatch?(g, f) }
    end

    attr_reader :src, :reason

    def initialize(path)
      @src = Source.new(path)
    end

    def bail(why)
      @reason = why
      nil
    end

    # The new text, or nil with a reason.
    def convert
      return bail(:no_code) unless src.header
      return bail(:preprocessed) if src.preprocessed?

      return bail(:a_prelude) if src.module_name.match?(/Prelude\z/)

      flags = Haskell.pragma_flags(src.pragmas)
      return bail(:no_implicit_prelude) if flags.include?(:no_implicit_prelude)

      @texts = src.code_texts
      @slines = src.stripped[0].lines
      @directive = Haskell.directive_lines(@texts)
      @depths = Haskell.cpp_depths(@texts)
      @decls = declarations
      preludes = @decls.select { |d| d.mod == 'Prelude' && !d.kind.to_s.start_with?('qualified') }
      return bail(:other_prelude) if preludes.empty? && @decls.any? { |d| d.mod.to_s.match?(/(\A|\.)\w*Prelude\z/) && d.kind != :qualified }
      return bail(:odd_prelude_import) if preludes.any? { |d| d.kind == :odd }
      return bail(:empty_prelude_import) if preludes.any? { |d| d.kind == :list && d.items.empty? }
      return bail(:prelude_under_cpp) if preludes.any? { |d| d.depth.positive? }

      if Whole.own_prelude?(src.path) && preludes.none? { |d| %i[hiding whole].include?(d.kind) }
        return bail(:no_implicit_prelude)
      end

      hidings = preludes.select { |d| d.kind == :hiding }
      wholes = preludes.select { |d| d.kind == :whole }
      return bail(:several_whole) if hidings.size + wholes.size > 1

      @exported = src.header.export_text.to_s.scan(/\bmodule\s+(#{Haskell::MODULE_NAME})/).flatten.to_set
      return bail(:reexports_prelude_list) if @exported.include?('Prelude') && (hidings + wholes).empty?

      hidden = hidings.flat_map { |d| d.items.flat_map { |i| hidden_names(i) } }.to_set
      edits = plan(preludes, hidden)
      return bail(:nothing_listed) if edits.empty?

      apply(edits, (hidings + wholes).empty?)
    end

    # `Foldable(..)` hides the class and every method the Prelude has.
    def hidden_names(item)
      name, kids = Whole.split_item(item)
      kids = Whole.homes.children_of(name) if kids == :all
      [name, *kids]
    end

    def plan(preludes, hidden)
      edits = {}
      body = body_text
      @decls.each do |d|
        next unless d.kind == :list && d.plain && Whole.home_modules.include?(d.mod)
        next if d.mod != 'Prelude' && @exported.include?(d.mod)

        if d.mod == 'Prelude' && preludes.none? { |p| %i[hiding whole].include?(p.kind) }
          edits[d] = []
          next
        end
        left = d.items.filter_map { |i| reduce(i, d.mod, hidden, body) }
        edits[d] = left if left != d.items
      end
      edits
    end

    def body_text
      last = @decls.map(&:last).max
      # with the pragmas and comments: a SPECIALISE pragma names types too
      last ? (@texts[(last + 1)..] || []).join : ''
    end

    # What is left of an import item once the Prelude is imported whole.
    def reduce(item, mod, hidden, body)
      name, kids = Whole.split_item(item)
      used = kids == :all ? hidden_names(item) : [name, *kids]
      return item if kids.is_a?(Array) && kids.include?('..') # a `type ..` wildcard
      return item if used.any? { |n| body.match?(/(?<![\w.])#{Regexp.escape(mod)}\.#{Regexp.escape(n)}(?![\w'])/) }

      t = Whole.table
      if Whole.parents.key?(name)
        return item if hidden.include?(name) || !t[[name, nil]].include?(mod)
        return nil if kids.nil?
        return (Whole::PARTIAL.include?(name) || (hidden_names(item) & hidden.to_a).any? ? item : nil) if kids == :all

        rest = kids.reject { |k| !hidden.include?(k) && t[[name, k]]&.include?(mod) }
        rest.empty? ? nil : Whole.homes.item_text(name, rest)
      elsif kids.nil? && (parent = Whole.parent_by_child[name]) && !name.match?(/\A[A-Z]/)
        !hidden.include?(name) && t[[parent, name]].include?(mod) ? nil : item
      else
        item
      end
    end

    # [name, children]: children nil, :all or a list; operators bare.
    def self.split_item(item)
      s = item.strip.sub(/\A(?:type|data)\s+/, '')
      if s.start_with?('(')
        close = s.index(')')
        name = s[1...close].strip
        rest = s[(close + 1)..].strip
      else
        name = s[/\A[\w'.]+/] || s
        rest = s[name.size..].strip
      end
      return [name, nil] if rest.empty?

      inner = rest[1...-1].strip
      return [name, :all] if inner == '..'

      [name, inner.split(',').map { |c| c.strip.sub(/\A(?:type|data)\s+/, '').delete('()').strip }.reject(&:empty?)]
    end

    def self.split_items(text)
      items = []
      depth = 0
      cur = +''
      text.each_char do |c|
        depth += 1 if c == '('
        depth -= 1 if c == ')'
        if c == ',' && depth.zero?
          items << cur
          cur = +''
        else
          cur << c
        end
      end
      (items << cur).map { |i| i.gsub(/\s+/, ' ').strip }.reject(&:empty?)
    end

    # The import declarations at the indentation of the module body.
    def declarations
      result = []
      k = 0
      while k < @slines.size
        m = !@directive[k] && @slines[k].match(/\A([ \t]*)import(?=\s)/)
        unless m
          k += 1
          next
        end
        first = k
        depth = paren(@slines[k])
        k += 1
        cpp = false
        while k < @slines.size
          if @directive[k]
            break unless depth.positive?

            cpp = true
          else
            l = @slines[k]
            blank = l.strip.empty?
            break if !blank && depth <= 0 && l[/\A[ \t]*/].size <= m[1].size
            break if blank && depth <= 0

            depth += paren(l)
          end
          k += 1
        end
        result << decl(first, k - 1, m[1], cpp)
      end
      result
    end

    def paren(line) = line.count('(') - line.count(')')

    def decl(first, last, indent, cpp)
      s = @slines[first..last].join.gsub(/\s+/, ' ').strip
      orig = @texts[first..last].join.gsub(/\s+/, ' ').strip
      m = s.match(/\Aimport (safe |qualified )*("[^"]*" ?)?(qualified )?(#{Haskell::MODULE_NAME})(.*)\z/)
      d = Decl.new(first: first, last: last, mod: m && m[4], kind: :odd, items: [], indent: indent, depth: @depths[first])
      return d if m.nil? || cpp

      rest = m[5].strip
      d.kind =
        if s.match?(/\bqualified\b/) then :qualified
        elsif rest.empty? then :whole
        elsif rest.start_with?('hiding') then :hiding
        elsif rest.start_with?('(') && rest.end_with?(')') then :list
        else :odd
        end
      d.items = Whole.split_items(rest[/\((.*)\)\z/m, 1].to_s) if %i[hiding list].include?(d.kind)
      # a comment, a SOURCE pragma or a package name makes a hand case
      d.plain = m[2].nil? && orig == s && m[1].nil?
      d
    end

    def apply(edits, insert)
      out = @texts.map(&:dup)
      out.each { |l| l << "\n" unless l.end_with?("\n") }
      anchor = edits.keys.select { |d| d.depth.zero? }.min_by(&:first)
      if insert && anchor.nil?
        return bail(:all_under_cpp)
      end

      edits.each do |d, left|
        lines = left.empty? ? [] : Format.import_line(d.mod, left).map { |l| "#{d.indent}#{l}\n" }
        lines.unshift("#{d.indent}import Prelude\n") if insert && d.equal?(anchor)
        out[d.first] = lines.join
        ((d.first + 1)..d.last).each { |k| out[k] = '' }
      end
      tidy(out, edits.keys)
      rebuild(out)
    end

    # Blank lines between two removed groups, and a conditional left empty.
    def tidy(out, decls)
      decls.sort_by(&:first).each do |d|
        next unless out[d.first].empty?

        above = d.first - 1
        above -= 1 while above >= 0 && out[above].empty?
        below = d.last + 1
        below += 1 while below < out.size && out[below].empty?
        next if above.negative? || below >= out.size

        if out[above].strip.empty? && out[below].strip.empty?
          out[below] = ''
        elsif out[above].match?(/\A[ \t]*#\s*if/) && out[below].match?(/\A[ \t]*#\s*endif/)
          out[above] = out[below] = ''
        end
      end
    end

    def rebuild(out)
      lines = src.lines.dup
      src.code_lines.each_with_index do |(i, old), k|
        old = "#{old}\n" unless old.end_with?("\n")
        next if out[k] == old

        eol = old.end_with?("\r\n") ? "\r\n" : "\n"
        lines[i] = out[k].lines.map { |l| src.prefix + l.sub(/\r?\n\z/) { eol } }.join
      end
      lines.join
    end
  end

  # Adds clashing names to the Prelude import of a file.
  class Hide
    IMPORT = /^([ \t]*|> ?)import Prelude(?:[ \t]+hiding[ \t]*\(((?:[^()]|\([^()]*\))*)\))?[ \t]*(--[^\n]*)?$/

    # file => names, from a compiler log: the reported names whose Prelude
    # import is the clashing one.
    def self.clashes(text, root)
      result = Hash.new { |h, k| h[k] = Set.new }
      text.gsub(/\e\[[0-9;]*m/, '').split(/^(?=\S[^\n]*?:\d+:\d+(?:-\d+)?: )/).each do |msg|
        next unless msg.match?(/\[GHC-(63397|87543)\]/)
        next unless msg.match?(/imported from ‘Prelude’/)

        file = File.expand_path(msg[/\A(\S[^\n]*?):\d+:\d+/, 1], root)
        # an included file has no import of its own: its includer does
        from = msg[/imported from ‘Prelude’ at\s+(\S+?):\s*\d/, 1]
        file = File.expand_path(from, root) if from && !file.match?(/\.(hs|lhs|hsc|x|y|ly)\z/)
        name = msg[/This binding for ‘(.*?)’ shadows/, 1] || msg[/Ambiguous occurrence ‘(.*?)’\./m, 1]
        result[file] << name.sub(/\APrelude\./, '') if name
      end
      result
    end

    def self.add(text, names)
      m = text.match(IMPORT) or return nil
      old = Whole.split_items(m[2].to_s)
      fresh = names.map { |n| n.match?(/\A[A-Za-z_]/) ? n : "(#{n})" } - old
      return nil if fresh.empty?

      lines = Format.import_line('Prelude hiding', Format.sort_items(old + fresh))
      m.pre_match + lines.map { |l| m[1] + l }.join("\n") + (m[3] ? "  #{m[3]}" : '') + m.post_match
    end
  end
end

# The modules of base that the Prelude imports, directly or not: an import of
# the Prelude there is a cycle.
def below_prelude
  seen = {}
  todo = ['Prelude']
  until todo.empty?
    f = "libraries/base/src/#{todo.pop.tr('.', '/')}.hs"
    next if seen.key?(f) || !File.file?(File.join(ROOT, f))

    seen[f] = true
    File.read(File.join(ROOT, f)).scan(/^import\s+(?:\{-#.*?#-\}\s*)?(?:safe\s+)?(?:qualified\s+)?([A-Z][\w.]*)/) { |(m)| todo << m }
  end
  seen
end

def sources(paths)
  tracked = IO.popen(['git', '-C', ROOT, 'ls-files', '-z', '-co', '--exclude-standard', '--', *paths], &:read).split("\0")
  skip = File.readlines(File.join(__dir__, 'skip.txt'), chomp: true).reject { |l| l.empty? || l.start_with?('#') }
  below = below_prelude
  tracked.reject { |f| below.key?(f) }.select { |f| f.match?(/\.(hs|lhs|hsc|hs-boot|hsig)\z/) && File.file?(File.join(ROOT, f)) }
         .reject { |f| File.symlink?(File.join(ROOT, f)) || skip.any? { |g| File.fnmatch?(g, f) } }
end

return unless $PROGRAM_NAME == __FILE__

cmd = ARGV.shift
dry = false
json = nil
root = ROOT
OptionParser.new do |o|
  o.on('--dry-run') { dry = true }
  o.on('--json F') { |f| json = f }
  o.on('--root D') { |d| root = File.expand_path(d) }
end.parse!(ARGV)

case cmd
when 'convert'
  todo = sources(ARGV)
  PreludeImports::Whole.table
  # one process per core: each takes every n-th file
  n = [Etc.nprocessors, todo.size, 1].then { |c, t, m| [[c, t].min, m].max }
  parts = Array.new(n) do |k|
    child = IO.popen('-')
    next child if child

    begin
      report = {}
      saved = 0
      todo.each_with_index do |f, i|
        next unless i % n == k

        path = File.join(ROOT, f)
        w = PreludeImports::Whole.new(path)
        new = begin
          w.convert
        rescue ArgumentError, NoMethodError => e
          report[f] = "error: #{e.class} #{e.message[0, 90]} #{e.backtrace[0][/\w+\.rb:\d+/]}"
          next
        end
        if new && new != w.src.text
          saved += w.src.text.count("\n") - new.count("\n")
          report[f] = 'converted'
          File.binwrite(path, new) unless dry
        else
          report[f] = (w.reason || :unchanged).to_s
        end
      end
      print JSON.generate([report, saved])
      $stdout.flush
    ensure
      exit!($!.nil?)
    end
  end
  report = {}
  saved = 0
  parts.each do |io|
    r, k = JSON.parse(io.read)
    io.close
    report.merge!(r)
    saved += k
  end
  File.write(json, JSON.pretty_generate(report)) if json
  report.values.tally.sort_by { |_, n| -n }.each { |r, n| puts format('%6d  %s', n, r) }
  puts "#{saved} lines saved"
when 'hide'
  total = 0
  found = Hash.new { |h, k| h[k] = Set.new }
  ARGV.each { |l| PreludeImports::Hide.clashes(File.binread(l).force_encoding('UTF-8').scrub, root).each { |f, ns| found[f].merge(ns) } }
  found.sort.each do |f, names|
    text = File.file?(f) && File.binread(f) # not every source is UTF-8
    new = text && PreludeImports::Hide.add(text, names.map(&:b))
    if new
      total += 1
      File.binwrite(f, new) unless dry
    end
    puts "#{new ? 'hid' : 'NOT DONE'} #{f.delete_prefix("#{ROOT}/")}: #{names.to_a.sort.join(' ')}"
  end
  puts "#{total} files changed"
else
  abort 'whole.rb convert|hide ...'
end
