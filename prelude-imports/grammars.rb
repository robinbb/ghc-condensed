#!/usr/bin/env ruby
# frozen_string_literal: true

# Gives an alex or happy grammar one `import Prelude (..)` that lists the
# names its generated module uses, where whole.rb gives any other module
# the whole Prelude.
#
#   ruby prelude-imports/grammars.rb merge FILE[=GENERATED]...
#   ruby prelude-imports/grammars.rb exact FILE GENERATED...
#   ruby prelude-imports/grammars.rb trim FILE LOG...
#
# `merge` moves the names of the Prelude that a grammar lists from their
# home modules (homes.txt) into one list; GENERATED is the module made from
# the grammar. `exact` replaces a whole
# `import Prelude`, or one with a hiding clause, by the names that the
# modules generated from the grammar use, one per variant (`-g`, `-c`,
# `--debug`), each with its `-ddump-minimal-imports` file somewhere below its
# directory. A method is listed without its class unless the code names the
# class. `trim` drops the names that the compiler calls redundant (GHC-38856)
# in the log of every variant, since another import provides them. The
# compiler checks the result: an unused item is an error, and so is a missing
# one.
require 'set'
require_relative 'whole'
require_relative 'lib/dump'

module PreludeImports
  class Grammar
    Decl = Struct.new(:first, :last, :mod, :kind, :items, keyword_init: true)
    IMPORT = /\A(?<pre>(?:> ?)?[ \t]*)import\s+(?<mod>[A-Z][\w.]*)\s*(?<hiding>hiding\s*)?(?<list>\(.*\))?\s*(?:--.*)?\z/m

    def initialize(path)
      @path = path
      @lines = File.binread(path).force_encoding('UTF-8').lines
    end

    # The imports of the header block, `{` to `}`, not those of a comment.
    def decls
      @decls ||= begin
        open = @lines.index { |l| l.match?(/\A(?:> ?)?[ \t]*\{(?!-)/) }
        out = []
        i = open || @lines.size
        while i < @lines.size && !@lines[i].match?(/\A(?:> ?)?\}/)
          if @lines[i].match?(/\A(?:> ?)?[ \t]*import\s+[A-Z]/)
            j = i
            j += 1 while @lines[i..j].join.then { |t| t.count('(') > t.count(')') } && j + 1 < @lines.size
            text = @lines[i..j].map.with_index { |l, k| k.zero? ? l : l.sub(/\A> ?/, '') }.join.gsub(/\s*\n\s*/, ' ')
            if (m = text.match(IMPORT))
              kind = m[:hiding] ? :hiding : m[:list] ? :list : :whole
              out << Decl.new(first: i, last: j, mod: m[:mod], kind: kind,
                              items: m[:list] ? Whole.split_items(m[:list].strip[1...-1]) : nil)
              @prefix ||= m[:pre]
            end
            i = j
          end
          i += 1
        end
        out
      end
    end

    def body
      @body ||= @lines[(decls.map(&:last).max.to_i + 1)..].join
    end

    def add(want, name, kids)
      return if Whole.homes.entities.none? { |e| e.parent == name || e.child == name }

      (want[name] ||= Set.new).merge(kids.is_a?(Array) ? kids : [])
    end

    # The items of the Prelude's list: a type with its constructors, a class
    # with its methods when the grammar names it, else the methods alone.
    def render(want)
      out = Set.new
      want.each do |name, kids|
        type = name.match?(/\A[A-Z]/)
        methods = kids.reject { |k| k.match?(/\A[A-Z]/) }
        if type && !kids.empty? && methods.size == kids.size && !body.match?(/(?<![\w.'])#{name}(?![\w'.])/)
          methods.each { |k| out << paren(k) }
        elsif kids.empty?
          out << paren(name)
        else
          out << "#{name}(#{kids.sort_by { |k| Format.sort_key(paren(k)) }.map { |k| paren(k) }.join(', ')})"
        end
      end
      Format.sort_items(out.to_a)
    end

    def paren(name) = name.match?(/\A[\w'\[]/) ? name : "(#{name})"

    def merge(generated = nil)
      code(generated) if generated
      return :whole if decls.any? { |d| d.mod == 'Prelude' && d.kind != :list }

      want = {}
      edits = {}
      decls.each do |d|
        next unless d.kind == :list && Whole.home_modules.include?(d.mod)

        left = d.items.filter_map do |i|
          rest = d.mod == 'Prelude' ? nil : Whole.allocate.reduce(i, d.mod, Set.new, '')
          name, kids = Whole.split_item(i)
          kept = rest ? Whole.split_item(rest)[1] : nil
          add(want, name, kids.is_a?(Array) ? kids - Array(kept) : kids) unless rest == i
          rest
        end
        edits[d] = left if left != d.items
      end
      write(edits, want)
    end

    # the code whose names decide whether a class is listed with its methods
    def code(*generated)
      @body = generated.map { |f| File.binread(f).force_encoding('UTF-8').lines.grep_v(/\A\s*import\b/).join }.join
    end

    def exact(generated)
      code(*generated)
      dumps = generated.map { |f| Dir.glob("#{File.dirname(f)}/**/*.imports").first or return :no_dump }
      old = decls.select { |d| d.mod == 'Prelude' && d.kind != :list }
      return :"#{old.size}_whole_imports" unless old.size == 1

      want = {}
      dumps.each do |f|
        Dump.read(f).entries.select { |e| e.module == 'Prelude' && !e.qualified && e.as.nil? }.each do |e|
          e.items.to_a.each { |i| n, k, = Dump.split_item(i); add(want, n, k == :all ? Whole.homes.children_of(n) : k) }
        end
      end
      write({ old[0] => [] }, want)
    end

    def trim(logs)
      names = logs.map do |l|
        File.binread(l).force_encoding('UTF-8').gsub(/\s*\n\s+/, ' ')
            .scan(/The import of ‘([^’]*(?:’[^’\s]*)*?)’ from module ‘Prelude’ is redundant/).flat_map { |(t)| t.split(/,\s*/) }.to_set
      end
      gone = names.reduce(:&) || Set.new
      d = decls.find { |x| x.mod == 'Prelude' && x.kind == :list }
      return :unchanged if gone.empty? || d.nil?

      left = d.items.filter_map do |i|
        name, kids = Whole.split_item(i)
        next i if kids == :all
        next (gone.include?(name) ? nil : i) if kids.nil?

        rest = kids.reject { |k| gone.include?(k) }
        # a class whose methods another import provides comes with them
        rest.empty? ? nil : Whole.homes.item_text(name, rest)
      end
      write({ d => left }, {})
    end

    def write(edits, want)
      return :unchanged if edits.empty?

      at = edits.keys.map(&:first).min
      new = {}
      edits.each do |d, left|
        new[d.first] = left.empty? ? [] : lines_for(d.mod, left)
        ((d.first + 1)..d.last).each { |k| new[k] = [] }
      end
      new[at] = lines_for('Prelude', render(want)) + new[at] unless want.empty?
      out = []
      blank = /\A>?\s*\z/
      @lines.each_with_index do |l, i|
        gone = new.key?(i) && new[i].empty?
        (new[i] || [l]).each { |t| out << t unless t.match?(blank) && @hole && out.last.to_s.match?(blank) }
        @hole = gone || (@hole && l.match?(blank))
      end
      return :unchanged if out == @lines

      File.binwrite(@path, out.join)
      :written
    end

    def lines_for(mod, items)
      Format.import_line(mod, items, width: 76 - @prefix.size).map { |l| "#{@prefix}#{l}\n" }
    end
  end
end

if $PROGRAM_NAME == __FILE__
  cmd, *files = ARGV
  case cmd
  when 'merge' then files.each { |a| f, g = a.split('=', 2); puts "#{f}: #{PreludeImports::Grammar.new(f).merge(g)}" }
  when 'trim' then puts "#{files[0]}: #{PreludeImports::Grammar.new(files[0]).trim(files[1..])}"
  when 'exact' then puts "#{files[0]}: #{PreludeImports::Grammar.new(files[0]).exact(files[1..])}"
  else abort File.read(__FILE__)[/^#   ruby.*?(?=^#\n)/m]
  end
end
