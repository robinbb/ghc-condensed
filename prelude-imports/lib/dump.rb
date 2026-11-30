# frozen_string_literal: true

module PreludeImports
  # A `-ddump-minimal-imports` file: one entry per (qualified, as, module)
  # key, with the import items GHC found used.
  class Dump
    Entry = Struct.new(:module, :qualified, :as, :source, :items)

    attr_reader :entries

    def self.read(path)
      new(File.binread(path))
    end

    def initialize(text)
      @entries = []
      # An import whose list does not fit on one line continues on
      # indented lines; join an entry until its parentheses balance.
      # Anything else is dropped, as are the exact-print annotations a
      # module compiled with -dppr-debug prints inside and after each
      # import.
      text = text.gsub(/\{EpAnn[^{}]*(?:\{[^{}]*\}[^{}]*)*\}/, '')
      buf = +''
      text.each_line do |l|
        l = l.chomp
        next if l.strip.empty?

        if !buf.empty? && balanced?(buf) && (l.start_with?('import') || !l.start_with?(' '))
          @entries << parse(buf)
          buf = +''
        end
        next if buf.empty? && !l.start_with?('import')

        buf << (buf.empty? ? l : ' ' + l.strip)
      end
      @entries << parse(buf) unless buf.empty?
    end

    def balanced?(s)
      s.count('(') == s.count(')')
    end

    # `import`, then any of `safe`, `qualified` and `{-# SOURCE #-}`, an
    # optional package, the module, an optional `as`, a postpositive
    # `qualified`, and the list.
    IMPORT = /\Aimport\s+((?:(?:safe|qualified|\{-#\s*(?:SOURCE|source)\s*#-\})\s+)*)(?:"[^"]*"\s+)?([A-Z][\w'.]*)(?:\s+(qualified))?(?:\s+as\s+([A-Z][\w'.]*))?(?:\s+(qualified))?\s*(?:\((.*)\))?\s*\z/m

    def parse(s)
      m = s.match(IMPORT)
      raise "cannot parse dump entry: #{s.inspect}" unless m

      prefix = m[1].split
      items = m[6] ? split_items(m[6]) : nil
      Entry.new(m[2], prefix.include?('qualified') || !m[3].nil? || !m[5].nil?, m[4], prefix.any? { |p| p.start_with?('{-#') }, items)
    end

    # Splits an import list on its top-level commas.
    def split_items(s)
      items = []
      depth = 0
      cur = +''
      s.each_char do |c|
        case c
        when '(' then depth += 1
        when ')' then depth -= 1
        end
        if c == ',' && depth.zero?
          items << cur.strip
          cur = +''
        else
          cur << c
        end
      end
      items << cur.strip unless cur.strip.empty?
      items.map { |it| it.gsub(/\s+/, ' ').gsub(/\( /, '(').gsub(/ \)/, ')') }
    end

    # The unqualified, unaliased entry for a module.
    def plain_entry(mod)
      @entries.find { |e| e.module == mod && !e.qualified && e.as.nil? && !e.source }
    end

    # An item split into [name, children]: children is nil for a bare
    # name, :all for `T(..)`, else the list of child names. Names come
    # without parentheses and without a `type` prefix.
    def self.split_item(item)
      # -dppr-debug adds a unique and a namespace to every name.
      item = item.gsub(/\{\([a-z]\) [a-z]+ \w+\}/, '')
      m = item.match(/\A(?:(type|pattern)\s+)?(\([^()]*\)|\[\]|[\w'.#]+)\s*(?:\((.*)\))?\z/m)
      raise "cannot parse import item: #{item.inspect}" unless m

      name = bare(m[2])
      children = if m[3].nil? then nil
                 elsif m[3].strip == '..' then :all
                 else m[3].split(',').map { |c| bare(c.strip) }
                 end
      [name, children, m[1]]
    end

    def self.bare(s)
      s.start_with?('(') ? s[1...-1].strip : s
    end
  end
end
