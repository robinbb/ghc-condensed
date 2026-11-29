# frozen_string_literal: true

module PreludeImports
  # Import lines filled greedily to a width.
  module Format
    WIDTH = 76

    # `import M (a, b, c)`, continued on lines aligned under the first
    # item when it does not fit; an item whose child list does not fit
    # either is broken after its commas, the children indented further.
    def self.import_line(mod, items, width: WIDTH)
      head = "import #{mod} ("
      indent = ' ' * head.size
      words = []
      items.each_with_index do |item, i|
        last = i == items.size - 1
        m = item.match(/\A(.*?)\((.*)\)\z/m)
        if m && m[2] != '..' && head.size + item.size + 1 > width
          children = m[2].split(/,\s*/)
          children.each_with_index do |c, j|
            text = (j.zero? ? "#{m[1]}(" : '') + c + (j == children.size - 1 ? ')' : ',')
            words << [text, j.positive?]
          end
          words.last[0] += last ? ')' : ','
        else
          words << [item + (last ? ')' : ','), false]
        end
      end
      lines = []
      cur = head
      words.each do |text, inner|
        if cur == head
          cur += text
        elsif cur.size + 1 + text.size <= width
          cur = "#{cur} #{text}"
        else
          lines << cur
          cur = indent + (inner ? '  ' : '') + text
        end
      end
      lines << cur
      lines
    end

    # Items sorted for reading: types and classes, then functions, then
    # operators, each alphabetically; a child list sorted the same way.
    def self.sort_items(items)
      items.sort_by { |it| sort_key(it) }
    end

    def self.sort_key(item)
      name = item.sub(/\Atype /, '').sub(/\(.*\z/m, '')
      bare = name.delete('()')
      kind = if bare.match?(/\A[A-Z]/) then 0
             elsif bare.match?(/\A[a-z_]/) then 1
             else 2
             end
      [kind, bare]
    end
  end
end
