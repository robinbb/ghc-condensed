# frozen_string_literal: true

require_relative 'format'

module PreludeImports
  # The table homes.rb writes: every Prelude entity with the modules that
  # export it, in preamble order. An entity is a parent (a type, a class or
  # a plain name) or a child of one (a constructor or a method).
  class Homes
    Entity = Struct.new(:parent, :child, :homes) do
      # The first home, and whether it exports the child without its parent.
      def home
        homes.first[0]
      end

      def plain?
        homes.first[1] == :plain
      end
    end

    attr_reader :entities, :priority, :type_operators, :header

    def self.load(path = File.join(__dir__, '..', 'homes.txt'))
      new(File.read(path))
    end

    def initialize(text)
      @entities = []
      @header = []
      @type_operators = []
      @priority = []
      text.each_line do |line|
        line = line.chomp
        if line.start_with?('#')
          @header << line
          @priority = line.sub('# Priority: ', '').split if line.start_with?('# Priority:')
          @type_operators << line.sub('# Type operator: ', '') if line.start_with?('# Type operator:')
          next
        end
        parent, child, homes = line.split("\t")
        homes = homes.split.map do |h|
          mod, form = h.split(':')
          [mod, form == 'plain' ? :plain : :under]
        end
        @entities << Entity.new(parent, child.empty? ? nil : child, homes)
      end
    end

    # Every name the Prelude exports, parents and children, as written in
    # source (operators without parentheses).
    def names
      @names ||= Set.new(@entities.flat_map { |e| [e.parent, e.child].compact })
    end

    # Preamble modules in order: every first home, Prelude last.
    def modules
      @modules ||= (priority + ['Prelude']).select { |m| @entities.any? { |e| e.home == m } }
    end

    # The import items of the preamble line for mod, as texts.
    def items_for(mod)
      ents = @entities.select { |e| e.home == mod }
      parents = ents.select { |e| e.child.nil? }.map(&:parent)
      items = []
      done = Set.new
      @entities.each do |e|
        next unless e.home == mod
        next if done.include?([e.parent, e.child])

        if e.child.nil?
          children = ents.select { |x| x.parent == e.parent && x.child && !x.plain? }.map(&:child)
          children.each { |c| done << [e.parent, c] }
          items << item_text(e.parent, children)
        elsif e.plain? || !parents.include?(e.parent)
          items << wrap(e.child)
        else
          children = ents.select { |x| x.parent == e.parent && x.child && !x.plain? }.map(&:child)
          children.each { |c| done << [e.parent, c] }
          items << item_text(e.parent, children)
        end
        done << [e.parent, e.child]
      end
      items
    end

    # The names (parents and plain children) and the parent -> children map
    # the preamble line for mod carries, for filtering a dump against it.
    def scope_for(mod)
      ents = @entities.select { |e| e.home == mod }
      parents = ents.select { |e| e.child.nil? }.map(&:parent).to_set
      plain = ents.select { |e| e.child && (e.plain? || !parents.include?(e.parent)) }.map(&:child).to_set
      children = Hash.new { |h, k| h[k] = Set.new }
      ents.each { |e| children[e.parent] << e.child if e.child && !plain.include?(e.child) && parents.include?(e.parent) }
      { parents: parents, plain: plain, children: children }
    end

    def preamble_items
      modules.to_h { |m| [m, Format.sort_items(items_for(m))] }
    end

    def item_text(parent, children)
      base = type_operator?(parent) ? "type #{wrap(parent)}" : wrap(parent)
      children.empty? ? base : "#{base}(#{children.map { |c| wrap(c) }.join(', ')})"
    end

    def type_operator?(name)
      @type_operators.include?(name)
    end

    # An operator is parenthesised in an import list.
    def wrap(name)
      name.match?(/\A[A-Za-z_]/) ? name : "(#{name})"
    end
  end
end
