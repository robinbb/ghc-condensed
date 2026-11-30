# frozen_string_literal: true

require 'set'
require_relative 'haskell'

module PreludeImports
  # One source file: its kind, the view of its Haskell code, the module
  # header, and the edits the tool makes to it.
  class Source
    KINDS = { '.hs' => :hs, '.hs-boot' => :hs, '.hsig' => :hs, '.hsc' => :hs, '.lhs' => :lhs,
              '.x' => :grammar, '.y' => :grammar }.freeze
    EXTENSIONS = KINDS.keys.freeze

    attr_reader :path, :kind, :text, :lines, :style, :code_lines, :prefix, :code

    def self.kind_of(path)
      KINDS[File.extname(path)] || (path.end_with?('.hs-boot') ? :hs : nil)
    end

    def initialize(path)
      @path = path
      @kind = Source.kind_of(path) || raise("#{path}: not a Haskell source")
      @text = File.binread(path)
      @lines = @text.lines
      @style = nil
      build_code_view
    end

    def boot?
      path.end_with?('.hs-boot')
    end

    # The code view: [file_line_index, text] per code line, the prefix each
    # code line carries in the file, and the file line that follows the
    # last code line (the `}` of a grammar header, an `\end{code}`).
    def build_code_view
      @prefix = ''
      @after_last = lines.size
      case kind
      when :hs
        @code_lines = lines.each_with_index.map { |l, i| [i, l] }
      when :lhs
        if lines.any? { |l| l.start_with?('\\begin{code}') }
          @style = :code
          @code_lines = []
          inside = false
          lines.each_with_index do |l, i|
            if l.start_with?('\\begin{code}')
              inside = true
            elsif l.start_with?('\\end{code}')
              inside = false
              @after_last = i if @after_last == lines.size && !@code_lines.empty?
            elsif inside
              @code_lines << [i, l]
            end
          end
        else
          @style = :bird
          # Bird tracks with or without a space after them: unlit replaces
          # the track by one space, so the top-level column depends on the
          # style, and the inserted lines follow the first code line's.
          first = lines.find { |l| l.start_with?('>') && !l.sub(/\A> ?/, '').match?(/\A\s*(\z|--|\{-)/) }
          @prefix = first && !first.start_with?('> ') ? '>' : '> '
          @code_lines = lines.each_with_index.select { |l, _| l.start_with?('>') }
                             .map { |l, i| [i, l.sub(/\A> ?/, '')] }
          @after_last = @code_lines.last[0] + 1 unless @code_lines.empty?
        end
      when :grammar
        @code_lines = []
        open = lines.index { |l| l.match?(/\A[ \t]*\{(?!-)/) }
        if open
          # The block runs to the brace that closes it, braces in the code
          # being balanced; comments and strings are seen through.
          rest = lines[open..].dup
          rest[0] = rest[0].sub(/\A[ \t]*\{/, '')
          stripped_rest, = Haskell.strip(rest.join)
          slines = stripped_rest.lines
          depth = 1
          rest.each_with_index do |l, j|
            close = nil
            slines[j].each_char.with_index do |c, col|
              depth += 1 if c == '{'
              depth -= 1 if c == '}'
              if depth.zero?
                close = col
                break
              end
            end
            if close
              @code_lines << [open + j, l[0...close] + "\n"] unless l[0...close].strip.empty?
              @after_last = open + j
              break
            end
            @code_lines << [open + j, l]
          end
        end
      end
      @code = @code_lines.map { |_, l| l.end_with?("\n") ? l : l + "\n" }.join
    end

    # The stripped code and its pragmas (memoised).
    def stripped
      @stripped ||= Haskell.strip(code)
    end

    def pragmas
      stripped[1]
    end

    # A source handed to a preprocessor (`{-# OPTIONS_GHC -F -pgmF prog #-}`):
    # the compiler reads the preprocessor's output, not this text.
    def preprocessed?
      Array(pragmas).join("\n").match?(/OPTIONS_GHC[^#]*(\s-F\b|-pgmF\b)/)
    end

    def header
      @header ||= Haskell.header(stripped[0])
    end

    def module_name
      header&.name || 'Main'
    end

    # Every module name a header line names: more than one when the header
    # sits under a preprocessor conditional with a different name per branch.
    def module_names
      code = stripped[0]
      names = []
      code.scan(/^[ \t]*module[ \t]+(#{Haskell::MODULE_NAME})/) do
        # `module X` inside an export list is a re-export, not a header.
        before = code[0...Regexp.last_match.begin(0)]
        names << Regexp.last_match(1) if before.count('(') == before.count(')')
      end
      names.uniq!
      names.empty? ? [module_name] : names
    end

    # File line index of code line k, or the line after the code view.
    def file_line(k)
      k < code_lines.size ? code_lines[k][0] : @after_last
    end

    def code_line_of_pos(pos)
      stripped[0][0...pos].count("\n")
    end

    def code_texts
      code_lines.map { |_, l| l }
    end

    # Where the preamble goes: a list of [code_line_index, after_blank],
    # one per module header (a preprocessor conditional may offer a header
    # per branch, and each branch gets the block), or a symbol naming why
    # it cannot be placed.
    def insertion_points
      h = header
      return :no_code unless h

      cpp = Haskell.cpp_depths(code_texts)
      if h.where_pos
        points = []
        Haskell.headers(stripped[0]).each do |hd|
          return :explicit_braces if hd.explicit_braces
          return :code_after_where if hd.code_after_where

          k = code_line_of_pos(hd.where_pos) + 1
          blank = false
          # Lines blank in the stripped code are blank or comment-only: a
          # comment opened on the header's line runs over them.
          slines = stripped[0].lines
          where_k = code_line_of_pos(hd.where_pos)
          # the stripper blanks pragmas, but an ANN, RULES or INLINE pragma is a
          # declaration the imports must precede: stop before it
          while k < code_lines.size && (slines[k] || '').strip.empty? &&
                !(code_texts[k] || '').match?(/\{-#\s*(?!LANGUAGE|OPTIONS|INCLUDE|LINE)[A-Za-z]/i) &&
                !(code_texts[k] || '').match?(/\A\s*#\s*include\b/)
            k += 1
            blank = true
          end
          # A header whose branch holds nothing (the next header follows) or
          # whose `where` sits in a conditional the point has left (the
          # other branch's header is the empty module) gets no block.
          next if (slines[k] || '').lstrip.start_with?('module ')
          if cpp[k].to_i != cpp[where_k].to_i
            # the first code sits under a conditional: the block goes right
            # after the header, before the conditional, for every branch
            k = where_k + 1
            blank = false
          end
          points << [k, blank]
        end
        points.uniq
      else
        k = code_line_of_pos(h.first_code_pos)
        # A pragma other than a file-header one (NOINLINE, RULES, ANN) is a
        # declaration the imports must precede; the scanner blanked it.
        # (the pragma name is case-insensitive to GHC: `{-# language ... #-}` too)
        if (m = code.match(/\{-#\s*(?!LANGUAGE|OPTIONS|INCLUDE|LINE)[A-Za-z]/i))
          k = [k, code[0...m.begin(0)].count("\n")].min
        end
        # First code under a conditional: the block goes before the
        # conditional, where it holds whichever branch is taken.
        k -= 1 while k.positive? && cpp[k].positive?
        return :headerless_in_cpp if cpp[k].positive?

        [[k, false]]
      end
    end

    # The indentation of the module body: that of the first code line at
    # or after code line k, so that a body indented under its header keeps
    # its layout when the preamble is placed before it.
    def body_indent(k)
      directive = Haskell.directive_lines(code_texts)
      # Comments are blanked in the stripped code, so a comment-only line
      # does not set the indentation.
      slines = stripped[0].lines
      while k < code_lines.size
        l = slines[k] || ''
        return l[/\A[ \t]*/] unless l.strip.empty? || directive[k]

        k += 1
      end
      ''
    end

    # Flags worth reporting that do not stop the insertion.
    def flags
      f = []
      h = header
      return f unless h

      cpp = Haskell.cpp_depths(code_texts)
      f << :header_in_cpp if h.where_pos && cpp[code_line_of_pos(h.where_pos)].positive?
      if h.export_text
        f << :reexports_prelude if h.export_text.match?(/(?<![\w'.])module\s+Prelude(?![\w'.])/)
        f << :reexports_module if h.export_text.match?(/(?<![\w'.])module\s+[A-Z]/)
      end
      f
    end

    def prelude_imports
      Haskell.prelude_imports(stripped[0])
    end

    def pragma_flags
      Haskell.pragma_flags(pragmas)
    end

    def language_extensions
      Haskell.language_extensions(pragmas)
    end

    # Does the module import the Prelude whole, bare or hiding some names?
    # A whole import under a CPP conditional does not count: the branch may
    # be dead (`#if !MIN_VERSION_base(4,6,0)`, `#ifdef __HADDOCK__`), and a
    # block the live branch makes redundant is reduced from the dump.
    def whole_prelude_import?
      cpp = Haskell.cpp_depths(code_texts)
      Haskell.imports_of(stripped[0], 'Prelude').any? { |line, kind, _| kind != :list && cpp[line].zero? }
    end

    def eol_of(i)
      l = lines[i] || lines.last || "\n"
      l.end_with?("\r\n") ? "\r\n" : "\n"
    end

    # Inserts code lines before code line k, with a blank line after them
    # when blank is set. Returns the new text.
    # Inserts the block at every point, last first so that the earlier
    # line numbers stay valid. Returns the new text.
    def insert_lines(points, new_lines)
      out = lines.dup
      points.sort_by { |k, _| -k }.each do |k, blank|
        at = file_line(k)
        eol = eol_of([at - 1, 0].max)
        indent = body_indent(k)
        block = new_lines.map { |l| prefix + indent + l + eol }
        block << (prefix.strip + eol) if blank
        out = out[0...at] + block + out[at..]
      end
      out.join
    end

    # The preamble into the branches of a conditional that lack a Prelude
    # import: `branches` as Haskell.incomplete_prelude_branches gives them.
    def insert_branch_blocks(branches, new_lines)
      out = lines.dup
      branches.sort_by { |k, _| -k }.each do |k, with_else|
        at = file_line(k)
        eol = eol_of([at - 1, 0].max)
        indent = body_indent(k)
        block = new_lines.map { |l| prefix + indent + l + eol }
        block.unshift(prefix + '#else' + eol) if with_else
        out = out[0...at] + block + out[at..]
      end
      out.join
    end

    # Finds the exact block of code lines (with the file's prefix) and
    # returns [first_file_line, count] or nil.
    def find_block(block_lines)
      n = block_lines.size
      return nil if lines.size < n

      first = /\A#{Regexp.escape(prefix)}([ \t]*)#{Regexp.escape(block_lines[0])}\z/
      (0..(lines.size - n)).each do |i|
        m = lines[i].chomp.match(first)
        next unless m

        indent = m[1]
        if (0...n).all? { |j| lines[i + j].chomp == prefix + indent + block_lines[j] }
          @block_indent = indent
          return [i, n]
        end
      end
      nil
    end

    # The longest run, at one place, of lines from block_lines in their
    # order (a block some lines of which were dropped by hand): [i, n,
    # lines], or nil when fewer than one line matches.
    def find_subblock(block_lines)
      best = nil
      lines.each_with_index do |l, i|
        text = l.chomp.delete_prefix(prefix)
        m = text.match(/\A([ \t]*)(.*)\z/)
        indent, body = m[1], m[2]
        k = Source.block_line_index(block_lines, body) or next
        run = [body]
        j = i + 1
        while j < lines.size && k < block_lines.size - 1
          b = lines[j].chomp.delete_prefix(prefix).delete_prefix(indent)
          k2 = Source.block_line_index(block_lines, b)
          break unless k2 && k2 > k
          run << b; k = k2; j += 1
        end
        if best.nil? || run.size > best[1]
          best = [i, run.size, run]
          @block_indent = indent
        end
      end
      best
    end

    # The index of the block line `text` is, or is a reduction of: the same
    # module, its items a subset of the block line's (a collect wrote it).
    def self.block_line_index(block_lines, text)
      k = block_lines.index(text)
      return k if k

      m = text.match(/\Aimport (\S+) \((.*)\)\z/) or return nil
      block_lines.index do |b|
        bm = b.match(/\Aimport (\S+) \((.*)\)\z/)
        bm && bm[1] == m[1] && (Source.split_top(m[2]) - Source.split_top(bm[2])).empty?
      end
    end

    def self.split_top(s)
      items = []; depth = 0; cur = +''
      s.each_char do |c|
        case c
        when '(' then depth += 1; cur << c
        when ')' then depth -= 1; cur << c
        when ',' then depth.zero? ? (items << cur.strip; cur = +'') : cur << c
        else cur << c
        end
      end
      items << cur.strip unless cur.strip.empty?
      items
    end

    # Replaces a found block with new lines; an empty replacement also
    # removes the blank line the insertion added when two blanks then meet.
    def replace_block(at, count, new_lines)
      eol = eol_of(at)
      indent = @block_indent || ''
      block = new_lines.map { |l| prefix + indent + l + eol }
      out = lines[0...at] + block + lines[(at + count)..]
      if new_lines.empty? && at.positive? && at < out.size &&
         out[at].strip == prefix.strip && out[at - 1].strip == prefix.strip
        out.delete_at(at)
      end
      out.join
    end

    def write(text)
      File.binwrite(path, text)
    end
  end
end
