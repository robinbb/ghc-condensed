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
      @gates = {}
      text.each_line do |line|
        line = line.chomp
        if line.start_with?('#')
          @header << line
          @priority = line.sub('# Priority: ', '').split if line.start_with?('# Priority:')
          @type_operators << line.sub('# Type operator: ', '') if line.start_with?('# Type operator:')
          if line.start_with?('# Gate:')
            mod, ext = line.sub('# Gate: ', '').split
            @gates[mod] = ext
          end
          @reexporters = line.sub('# Reexports Prelude: ', '').split if line.start_with?('# Reexports Prelude:')
          if line.start_with?('# Gate-name:')
            name, ext = line.sub('# Gate-name: ', '').split
            (@name_gates ||= {})[name] = ext
          end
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

# The children the table records under a parent, and a child's parent.
def children_of(parent)
  @entities.select { |e| e.parent == parent }.filter_map(&:child)
end

def parent_of(child)
  @entities.find { |e| e.child == child }&.parent
end

# Preamble modules in order: every first home, Prelude last.
def modules
      @modules ||= (priority + ['Prelude']).select { |m| @entities.any? { |e| e.home == m } }
    end

    # The import items of the preamble line for mod, as texts; with
    # extensions given, the entities gated by name are kept only when the
    # module enables their extension.
    def items_for(mod, extensions = nil)
      ents = @entities.select { |e| e.home == mod }
      if extensions
        gates = @name_gates || {}
        ents = ents.reject { |e| (g = gates[e.child || e.parent]) && !extensions.include?(g) }
      end
      parents = ents.select { |e| e.child.nil? }.map(&:parent)
      items = []
      done = Set.new
      ents.each do |e|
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
      # the parent of each plain child: a dump names a used method under its
      # class even when the import listed the method alone
      plain_by_parent = Hash.new { |h, k| h[k] = Set.new }
      ents.each { |e| plain_by_parent[e.parent] << e.child if e.child && plain.include?(e.child) }
      { parents: parents, plain: plain, children: children, plain_by_parent: plain_by_parent }
    end

    def preamble_items
      modules.to_h { |m| [m, Format.sort_items(items_for(m))] }
    end

    # The extension a home's line needs, or nil when every module gets it.
    def gate_for(mod)
      @gates[mod]
    end

    # Modules whose whole import provides the Prelude's names too.
    def prelude_reexporters
      @reexporters || []
    end

    # The preamble lines a module with the given extensions receives.
    def preamble_lines(extensions = nil)
      modules.flat_map do |mod|
        next [] if extensions && @gates[mod] && !extensions.include?(@gates[mod])

        items = Format.sort_items(items_for(mod, extensions))
        next [] if items.empty?

        Format.import_line(mod, items)
      end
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
