# frozen_string_literal: true

module PreludeImports
  # The little of a .cabal file the tool needs: the package's name and
  # version, its default extensions, and which component a source belongs
  # to, by hs-source-dirs and main-is. Conditionals are read through, so a
  # directory listed under any branch counts.
  class Cabal
    Stanza = Struct.new(:kind, :name, :source_dirs, :main_is)

    attr_reader :path, :name, :version, :stanzas

    # The nearest .cabal file at or above dir, stopping at root (inclusive).
    def self.nearest(dir, root)
      dir = File.expand_path(dir)
      root = File.expand_path(root)
      loop do
        found = Dir.glob(File.join(dir, '*.cabal')).reject { |f| f.include?('/dist') }
        found = Dir.glob(File.join(dir, '*.cabal.in')) if found.empty?
        return found.min unless found.empty?
        return nil if dir == root || dir == '/'

        dir = File.dirname(dir)
      end
    end

    def initialize(path)
      @path = path
      @text = File.binread(path)
      @name = field_value('name')
      @version = field_value('version')
      @stanzas = parse_stanzas
    end

    def dir
      File.dirname(path)
    end

    # The extensions named in any default-extensions field.
    def default_extensions
      exts = []
      @text.scan(/^[ \t]*default-extensions[ \t]*:[ \t]*(.*(?:\n[ \t]+[^\s:][^\n]*)*)/i) do |m|
        exts.concat(m[0].split(/[\s,]+/).reject(&:empty?))
      end
      exts.reject { |e| e.start_with?('--') }
    end

    def field_value(name)
      m = @text.match(/^#{name}[ \t]*:[ \t]*(\S+)/i)
      m && m[1]
    end

    STANZA = /\A(library|executable|test-suite|benchmark|foreign-library|common)\b[ \t]*([\w.-]+)?/i

    def parse_stanzas
      stanzas = []
      cur = nil
      @text.each_line do |l|
        if (m = l.match(STANZA))
          cur = Stanza.new(m[1].downcase, m[2], [], nil)
          stanzas << cur
          next
        end
        next unless cur

        if (m = l.match(/\A[ \t]+hs-source-dirs[ \t]*:[ \t]*(.*)/i))
          cur.source_dirs.concat(m[1].split(/[\s,]+/).reject(&:empty?))
        elsif (m = l.match(/\A[ \t]+main-is[ \t]*:[ \t]*(\S+)/i))
          cur.main_is ||= m[1]
        end
      end
      stanzas.each { |s| s.source_dirs << '.' if s.source_dirs.empty? }
      stanzas.reject { |s| s.kind == 'common' }
    end

    # The stanzas a source file (path relative to the package dir) can
    # belong to: those with a source dir prefixing it, and for a main
    # module those whose main-is names it.
    def stanzas_for(rel, main: false)
      hits = stanzas.select do |s|
        s.source_dirs.any? do |d|
          d = d.sub(%r{\A\./}, '')
          d == '.' || rel.start_with?(d.chomp('/') + '/')
        end
      end
      # A main module belongs to the stanzas whose main-is names it, and to
      # no other: a Setup.hs under a stanza's `.` source dir is nobody's.
      if main
        return hits.select { |s| s.main_is && s.source_dirs.any? { |d| File.join(d, s.main_is).sub(%r{\A\./}, '') == rel } }
      end
      hits
    end

    # The directory under dist/<...>/<pkg>-<ver>/ that holds a stanza's
    # build products.
    def self.component_dir(stanza)
      case stanza.kind
      when 'library' then stanza.name ? "l/#{stanza.name}/build" : 'build'
      when 'executable' then "x/#{stanza.name}/build/#{stanza.name}/#{stanza.name}-tmp"
      when 'test-suite' then "t/#{stanza.name}/build/#{stanza.name}/#{stanza.name}-tmp"
      when 'benchmark' then "b/#{stanza.name}/build/#{stanza.name}/#{stanza.name}-tmp"
      when 'foreign-library' then "f/#{stanza.name}/build/#{stanza.name}/#{stanza.name}-tmp"
      end
    end
  end
end
