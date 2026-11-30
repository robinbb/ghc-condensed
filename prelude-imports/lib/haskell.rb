# frozen_string_literal: true

module PreludeImports
  # Enough of a Haskell scanner to find a module's header, its pragmas, its
  # imports and its preprocessor lines, on the code view of a source file.
  module Haskell
    # A preprocessor line: C preprocessor directives, hsc2hs directives (a
    # double hash passes a directive through to the generated module) and
    # a shebang.
    CPP_DIRECTIVE = /\A(?:#!|[ \t]*\#{1,2}[ \t]*(if|ifdef|ifndef|elif|else|endif|define|undef|include|error|warning|line|pragma|def|let|enum|const|const_str|peek|poke|ptr|offset|size|alignment|type|starttype|stoptype|field)\b)/

    # Replaces comments with spaces, keeps every newline in place, blanks the
    # inside of string and character literals and preprocessor lines, and
    # returns [stripped, pragmas], the pragmas being the texts of every
    # `{-# ... #-}` met.
    def self.strip(code)
      out = code.dup
      pragmas = []
      i = 0
      n = code.size
      line_start = true
      while i < n
        c = code[i]
        if line_start && code[i..].match?(CPP_DIRECTIVE)
          # A directive continues on the next line after a backslash.
          loop do
            j = code.index("\n", i) || n
            blank(out, i, j)
            continued = code[i...j].rstrip.end_with?('\\') && j < n
            i = j
            break unless continued

            i += 1
          end
          next
        end
        line_start = false
        if c == "\n"
          line_start = true
          i += 1
        elsif c == '{' && code[i + 1] == '-'
          j = block_comment_end(code, i)
          pragmas << code[i...j] if code[i + 2] == '#'
          blank(out, i, j)
          i = j
        elsif c == '-' && code[i + 1] == '-' && line_comment?(code, i)
          j = code.index("\n", i) || n
          blank(out, i, j)
          i = j
        elsif c == '"'
          j = string_end(code, i)
          blank(out, i + 1, j - 1) if j - 1 > i + 1
          i = j
        elsif c == "'"
          if i.positive? && code[i - 1].match?(/[\w']/)
            i += 1 # a prime in an identifier
          elsif (j = char_literal_end(code, i))
            blank(out, i + 1, j - 1)
            i = j
          else
            i += 1 # a Template Haskell quote
          end
        else
          i += 1
        end
      end
      [out, pragmas]
    end

    def self.blank(out, from, to)
      (from...to).each { |k| out[k] = ' ' unless out[k] == "\n" }
    end

    # `--` starts a comment unless the dashes are part of an operator
    # symbol such as `-->`.
    def self.line_comment?(code, i)
      j = i
      j += 1 while code[j] == '-'
      code[j].nil? || !code[j].match?(%r{[!#$%&*+./<=>?@\\^|~:]})
    end

    def self.block_comment_end(code, i)
      depth = 0
      n = code.size
      while i < n
        if code[i] == '{' && code[i + 1] == '-'
          depth += 1
          i += 2
        elsif code[i] == '-' && code[i + 1] == '}'
          depth -= 1
          i += 2
          return i if depth.zero?
        else
          i += 1
        end
      end
      n
    end

    def self.string_end(code, i)
      i += 1
      n = code.size
      while i < n
        case code[i]
        when '\\' then i += 2
        when '"' then return i + 1
        when "\n" then return i # unterminated: a lexer error or a gap we do not follow
        else i += 1
        end
      end
      n
    end

    # Position after a character literal starting at i, or nil.
    def self.char_literal_end(code, i)
      if code[i + 1] == '\\'
        m = code[(i + 2)..].match(/\A(?:x[0-9a-fA-F]+|o[0-7]+|\d+|\^[A-Z@\[\\\]^_]|[A-Z]{2,3}|.)'/m)
        m ? i + 2 + m[0].size : nil
      elsif code[i + 1] && code[i + 1] != "\n" && code[i + 2] == "'"
        i + 3
      end
    end

    MODULE_NAME = /[A-Z][\w']*(?:\.[A-Z][\w']*)*/

    Header = Struct.new(:name, :where_pos, :export_text, :explicit_braces, :code_after_where,
                        :first_code_pos, keyword_init: true)

    # The module header of stripped code: name, the position just after
    # `where`, and the export list; or the position of the first code when
    # there is no header. nil when there is no code at all.
    def self.header(stripped)
      i = stripped.index(/\S/)
      return nil unless i

      unless stripped[i, 6] == 'module' && (stripped[i + 6].nil? || stripped[i + 6].match?(/\s/))
        return Header.new(name: 'Main', first_code_pos: i)
      end

      header_at(stripped, i)
    end

    # Every module header in the code: more than one when a preprocessor
    # conditional offers a header per branch. A `module X` inside an export
    # list (a re-export) sits inside parentheses and is not one.
    def self.headers(stripped)
      result = []
      stripped.scan(/^[ \t]*module(?=\s)/) do
        i = Regexp.last_match.end(0) - 6
        before = stripped[0...i]
        next unless before.count('(') == before.count(')')

        h = header_at(stripped, i)
        result << h if h&.where_pos
      end
      result
    end

    # The header whose `module` keyword starts at i.
    def self.header_at(stripped, i)
      j = i + 6
      j = skip_ws(stripped, j)
      m = stripped[j..].match(/\A#{MODULE_NAME}/)
      return nil unless m

      name = m[0]
      j = skip_ws(stripped, j + name.size)
      # Several `module X` lines under preprocessor branches may share one
      # export list and `where` (filepath's templates); the chain is one
      # header, named after its first line.
      while stripped[j, 6] == 'module' && stripped[j + 6]&.match?(/\s/)
        k = skip_ws(stripped, j + 6)
        alt = stripped[k..].match(/\A#{MODULE_NAME}/)
        break unless alt

        j = skip_ws(stripped, k + alt[0].size)
      end
      export_text = nil
      if stripped[j] == '('
        k = matching_paren(stripped, j)
        return nil unless k

        export_text = stripped[(j + 1)...k]
        j = skip_ws(stripped, k + 1)
      end
      return nil unless stripped[j, 5] == 'where' && (stripped[j + 5].nil? || stripped[j + 5].match?(/[^\w']/))

      where_pos = j + 5
      rest = stripped[where_pos..(stripped.index("\n", where_pos) || stripped.size)]
      Header.new(name: name, where_pos: where_pos, export_text: export_text,
                 explicit_braces: rest.lstrip.start_with?('{'),
                 code_after_where: !rest.strip.empty?)
    end

    def self.skip_ws(s, j)
      j += 1 while s[j]&.match?(/\s/)
      j
    end

    def self.matching_paren(s, j)
      depth = 0
      while j < s.size
        case s[j]
        when '(' then depth += 1
        when ')'
          depth -= 1
          return j if depth.zero?
        end
        j += 1
      end
      nil
    end

    # Whether the code refers to a Prelude name qualified (`Prelude.foldr`,
    # `Prelude.GT`), which the implicit import allowed; import and module
    # lines are left out, where `Prelude.` starts a longer module name.
    # A Template Haskell name quote, 'Prelude.fmap, counts too.
    QUALIFIED_PRELUDE = %r{(?<![\w.])Prelude\.(?:[a-z_][\w']*|[A-Z][\w']*|[!#$%&*+./<=>?@\\^|~:-]+)}
    def self.qualified_prelude_refs?(stripped)
      stripped.each_line.any? { |l| !l.match?(/\A\s*(import|module)\b/) && l.match?(QUALIFIED_PRELUDE) }
    end

    # Explicit imports of Prelude: [[line_index, package_qualified?]].
    IMPORT_PRELUDE = /^[ \t]*import\s+(?:(?:qualified|safe)\s+)*("[^"]*"\s+)?(?:qualified\s+)?Prelude(?![\w'.])/
    def self.prelude_imports(stripped)
      result = []
      stripped.scan(IMPORT_PRELUDE) do
        pos = Regexp.last_match.begin(0)
        result << [stripped[0...pos].count("\n"), !Regexp.last_match(1).nil?]
      end
      result
    end

    # Unqualified, unaliased imports of a module: [[line_index, kind, items]]
    # with kind :bare, :list or :hiding and items the list text (or nil).
    IMPORT_ANY = /^[ \t]*import\s+(?:(?:qualified|safe)\s+)*("[^"]*"\s+)?(qualified\s+)?(#{MODULE_NAME})(?![\w'.])([ \t]*\n?[ \t]*)?/
    def self.imports_of(stripped, mod)
      result = []
      stripped.scan(IMPORT_ANY) do
        m = Regexp.last_match
        next unless m[3] == mod
        # `qualified` before or after the package name: not an unqualified
        # import (this includes the tool's own `import qualified Prelude`).
        next if m[2] || m[0][0...m.begin(3)].match?(/\bqualified\b/)

        pos = m.begin(0)
        line = stripped[0...pos].count("\n")
        # The list, `hiding` or `as` may start on the next line. A bare
        # import followed by an operator definition `(+++) ...` is then
        # misread as a list, which only keeps a preamble line that a bare
        # import would have made redundant: the safe direction.
        j = skip_ws(stripped, m.end(3))
        rest = stripped[j, 12] || ''
        # `import M as X` without `qualified` still imports unqualified
        if rest.match?(/\Aas\b/) && (alias_m = stripped[j..].match(/\Aas\s+[A-Z][\w.']*/))
          j = skip_ws(stripped, j + alias_m[0].size)
          rest = stripped[j, 12] || ''
        end
        if rest.match?(/\A(as|qualified)\b/)
          next
        elsif rest.start_with?('hiding')
          k = stripped.index('(', j)
          e = k && matching_paren(stripped, k)
          result << [line, :hiding, e ? stripped[(k + 1)...e] : nil]
        elsif rest.start_with?('(')
          e = matching_paren(stripped, j)
          result << [line, :list, e ? stripped[(j + 1)...e] : nil]
        else
          result << [line, :bare, nil]
        end
      end
      result
    end

    def self.skip_ws_inline(s, j)
      j += 1 while s[j] == ' ' || s[j] == "\t"
      j
    end

    # Whether the pragmas enable one of the names, as an extension or as a
    # -X flag; `-F` means the file is replaced by a preprocessor.
    # The names a module's LANGUAGE pragmas and OPTIONS -X flags enable.
    def self.language_extensions(pragmas)
      names = Set.new
      pragmas.each do |p|
        m = p.match(/\A\{-#\s*(LANGUAGE|OPTIONS_GHC|OPTIONS)\b(.*?)#-\}\z/mi)
        next unless m

        if m[1].casecmp?('LANGUAGE')
          m[2].split(',').each { |n| names << n.strip }
        else
          m[2].scan(/(?<!\S)-X(\w+)/) { |(n)| names << n }
        end
      end
      names
    end

    def self.pragma_flags(pragmas)
      flags = Set.new
      pragmas.each do |p|
        m = p.match(/\A\{-#\s*(LANGUAGE|OPTIONS_GHC|OPTIONS)\b(.*?)#-\}\z/mi)
        next unless m

        body = m[2]
        flags << :no_implicit_prelude if body.match?(/(?<![\w'])(-X)?NoImplicitPrelude(?![\w'])/)
        flags << :rebindable_syntax if body.match?(/(?<![\w'])(-X)?RebindableSyntax(?![\w'])/)
        flags << :preprocessed if !m[1].casecmp?('LANGUAGE') && body.match?(/(?<!\S)-F(?!\S)/)
      end
      flags
    end

    # Preprocessor nesting depth before each line of the (unstripped) code.
    def self.cpp_depths(lines)
      depth = 0
      lines.map do |l|
        before = depth
        if (m = l.match(CPP_DIRECTIVE))
          case m[1]
          when 'if', 'ifdef', 'ifndef' then depth += 1
          when 'endif' then depth -= 1
          end
        end
        before
      end
    end

    # The branches of the conditionals holding the given Prelude import
    # lines that have no Prelude import of their own: [[code_line, else?]],
    # the code line the preamble goes before and whether an `#else` must
    # open the branch first (a conditional without one). :complete when
    # every branch has an import, a symbol naming the obstacle otherwise
    # (a branch that holds a module header is left alone: it is a stub).
    def self.incomplete_prelude_branches(texts, import_lines, header_lines)
      kinds = texts.map do |l|
        m = l.match(CPP_DIRECTIVE)
        m && %w[if ifdef ifndef elif else endif].include?(m[1]) ? m[1] : nil
      end
      points = []
      done = []
      import_lines.each do |p|
        nest = 0
        open = nil
        (p - 1).downto(0) do |k|
          case kinds[k]
          when 'endif' then nest += 1
          when 'if', 'ifdef', 'ifndef'
            break (open = k) if nest.zero?

            nest -= 1
          end
        end
        return :no_conditional unless open
        next if done.include?(open)

        done << open
        seps = [open]
        close = nil
        nest = 0
        (open + 1).upto(texts.size - 1) do |k|
          case kinds[k]
          when 'if', 'ifdef', 'ifndef' then nest += 1
          when 'endif'
            break (close = k) if nest.zero?

            nest -= 1
          when 'elif', 'else' then seps << k if nest.zero?
          end
        end
        return :unterminated unless close
        # A second conditional with a Prelude import of its own: the taken
        # branches of both combine, and a completion of one would import
        # the Prelude twice in some configuration. Hand work.
        return :several if done.size > 1

        (seps + [close]).each_cons(2) do |a, b|
          body = (a + 1)...b
          next if import_lines.any? { |l| body.cover?(l) } || header_lines.any? { |l| body.cover?(l) }

          points << [a + 1, false]
        end
        points << [close, true] unless kinds[seps.last] == 'else'
      end
      points.empty? ? :complete : points
    end

    # Which lines are preprocessor lines: a directive and the lines a
    # trailing backslash continues it on.
    def self.directive_lines(lines)
      continued = false
      lines.map do |l|
        is = continued || l.match?(CPP_DIRECTIVE)
        continued = is && l.rstrip.end_with?('\\')
        is
      end
    end

    # Index of the line after which depth returns to zero, starting from
    # line i (inclusive of its directive), or nil.
    def self.cpp_close(lines, i)
      depth = cpp_depths(lines)[i]
      depth += 1 if lines[i].match?(/\A[ \t]*\#{1,2}[ \t]*if/)
      (i...lines.size).each do |k|
        next if k == i && !lines[k].match?(/\A[ \t]*\#{1,2}[ \t]*endif/)

        depth -= 1 if lines[k].match?(/\A[ \t]*\#{1,2}[ \t]*endif/)
        depth += 1 if k > i && lines[k].match?(/\A[ \t]*\#{1,2}[ \t]*if/)
        return k if depth <= 0
      end
      nil
    end
  end
end
