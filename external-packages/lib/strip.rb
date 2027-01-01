# frozen_string_literal: true

# Rewrites the names of language extensions that this compiler no longer
# accepts in package sources: a LANGUAGE pragma, an OPTIONS_GHC -X flag,
# a cabal extensions field or a cabal ghc-options -X flag naming one
# would be rejected as unsupported. A removed extension's name is
# dropped, in either polarity. A renamed extension (a deprecated alias
# the compiler no longer accepts) takes its current name, or is dropped
# when the same polarity of that name is already there. Only the names
# change; the surrounding layout is kept, and a pragma, flag or field
# left with nothing in it goes with its line. An extension that set a
# default for every instance of its module (OverlappingInstances,
# IncoherentInstances) is dropped like the others; the per-instance
# pragmas a package then needs are edited in and noted in the manifest's
# `patched` field.
module Strip
  # The extensions this compiler has removed. Their behaviour is fixed
  # (always on, or always off for CUSKs, StarIsType, DeepSubsumption,
  # NPlusKPatterns, NondecreasingIndentation, RecursiveDo, ApplicativeDo,
  # QualifiedDo, NumDecimals, QualifiedStrings, Arrows, ImplicitPrelude and
  # ImplicitParams),
  # so dropping the name changes nothing the compiler could still do for the
  # package.
  REMOVED = %w[
    AlternativeLayoutRule AlternativeLayoutRuleTransitional ApplicativeDo
    Arrows AutoDeriveTypeable BinaryLiterals ConstrainedClassMethods CUSKs
    DataKinds DatatypeContexts DeepSubsumption DeriveDataTypeable
    DisambiguateRecordFields DoRec DuplicateRecordFields
    ExistentialQuantification ExplicitForAll ExplicitLevelImports
    ExplicitNamespaces FlexibleContexts FlexibleInstances GADTs GADTSyntax
    HexFloatLiterals ImplicitParams ImplicitPrelude
    ImplicitStagePersistence ImpredicativeTypes IncoherentInstances
    InstanceSigs KindSignatures
    LambdaCase LexicalNegation ListTuplePuns MonoLocalBinds MonomorphismRestriction
    MultilineStrings
    MultiParamTypeClasses NamedFieldPuns NegativeLiterals
    NondecreasingIndentation NPlusKPatterns
    NullaryTypeClasses NumDecimals NumericUnderscores OverlappingInstances
    ParallelArrays ParallelListComp PatternSignatures PolyKinds QualifiedDo
    QualifiedStrings RankNTypes RebindableSyntax RecursiveDo RelaxedPolyRec
    ScopedTypeVariables StandaloneKindSignatures StarIsType
    TraditionalRecordSyntax TypeFamilies TypeInType TypeSynonymInstances
  ].freeze

  # Deprecated aliases this compiler has removed, with the name it still
  # accepts. The alias meant exactly the current name, so renaming it
  # changes nothing for the package either.
  RENAMED = {
    'PolymorphicComponents' => 'RankNTypes',
    'Rank2Types' => 'RankNTypes',
    'RecordPuns' => 'NamedFieldPuns'
  }.freeze

  # Warning flags this compiler has removed: the behaviour is a hard error
  # (unused imports and dodgy imports since 2026-11-30), so the flag that
  # enabled, disabled or softened it, in every spelling, goes from OPTIONS
  # pragmas and cabal ghc-options; the compiler would only warn about an
  # unrecognised flag.
  # The three warning flags deleted on their own, then the warning flags
  # that went with a deleted extension, then the unrecognised-flag warning
  # itself, which has no flag any more.
  REMOVED_WARNINGS = %w[unused-imports dodgy-imports
                        operator-whitespace-ext-conflict
                        star-is-type star-binder implicit-prelude
                        monomorphism-restriction data-kinds-tc
                        alternative-layout-rule-transitional
                        unrecognised-warning-flags unused-local-binds
                        inaccessible-code overlapping-patterns
                        unused-pattern-binds incomplete-patterns
                        incomplete-uni-patterns dodgy-exports
                        duplicate-exports missing-fields
                        missing-methods incomplete-record-selectors
                        incomplete-record-updates unused-matches
                        unused-foralls unbanged-strict-patterns
                        hi-shadowing unused-top-binds unused-binds
                        unused-record-wildcards
                        redundant-record-wildcards
                        compat-unqualified-imports
                        noncanonical-monadfail-instances
                        missing-monadfail-instances semigroup
                        duplicate-constraints implicit-kind-vars
                        missing-exported-sigs missing-local-sigs
                        forall-identifier loopy-superclass-solve
                        badly-staged-types unused-do-bind
                        wrong-do-bind pattern-namespace-specifier
                        tabs unrecognised-pragmas misplaced-pragmas
                        empty-enumerations overflowed-literals
                        deriving-typeable identities
                        unused-type-patterns inline-rule-shadowing
                        rule-lhs-equalities useless-specialisations
                        useless-specializations unusable-unpack-pragmas
                        redundant-strictness-flags
                        simplifiable-class-constraints
                        gadt-mono-local-binds invalid-haddock
                        ambiguous-fields deriving-defaults
                        name-shadowing
                        noncanonical-monoid-instances
                        noncanonical-monad-instances
                        unicode-bidirectional-format-characters
                        deprecated-pragmas
                        unused-packages trustworthy-safe].freeze
  REMOVED_WARNING_FLAG = /\s*-(?:W(?:no-|error=|warn=|no-error=)?|f(?:no-)?warn-)(?:#{REMOVED_WARNINGS.join('|')})\b/
  # The spellings gone on 2026-12-13: the old -fwarn-/-fno-warn- form of
  # every flag, -Wnot, and the alias -Wwarnings-deprecations, rewritten to
  # the current ones in an OPTIONS pragma or a ghc-options field.
  OLD_SPELLING = /-f(no-)?warn-([a-z][a-z0-9-]*)/
  RENAMED_WARNINGS = { 'warnings-deprecations' => 'deprecations' }.freeze


  SOURCE_GLOB = '**/*.{hs,lhs,hsc,hs-boot,hsig,x,y,chs,cpphs,bkp,cabal}'

  MARK = "\0strip\0"

  module_function

  # Parser test fixtures: Haskell sources and cabal files a package reads
  # as data, which its golden tests expect verbatim. The strip leaves them
  # alone.
  # cabal-install's init tests hold Haskell sources as string literals, and
  # the strip does not see strings: the one real pragma of the module that
  # named a removed extension was dropped by hand.
  FIXTURES = %w[haskell-src-exts/tests/examples/ Cabal-tests/tests/ParserTests/
                cabal-testsuite/PackageTests/Check/
                cabal-install/tests/UnitTests/Distribution/Client/Init/NonInteractive.hs].freeze

  # Rewrites every source and cabal file under dir. Returns the changed paths.
  def tree(dir, names = REMOVED, renamed = RENAMED)
    files = Dir.glob(File.join(dir, SOURCE_GLOB), File::FNM_DOTMATCH)
                .reject { |f| f.match?(%r{/dist(-newstyle)?/}) || f.include?('/.git/') || File.symlink?(f) || !File.file?(f) }
                .reject { |f| FIXTURES.any? { |x| f.include?(x) } }
                .sort
    files.select { |f| file(f, names, renamed) }
  end

  # Rewrites one file. Returns whether it changed.
  def file(path, names = REMOVED, renamed = RENAMED)
    # Bytes in, bytes out: the names are ASCII, so a source in any
    # encoding comes through unchanged apart from them.
    old = File.binread(path)
    new = text(old, names, renamed, cabal: path.end_with?('.cabal', '.cabal.in'))
    return false if new == old

    File.binwrite(path, new)
    true
  end

  def text(text, names = REMOVED, renamed = RENAMED, cabal: false)
    return text unless (names + renamed.keys + REMOVED_WARNINGS + RENAMED_WARNINGS.keys).any? { |n| text.include?(n) } ||
                       text.match?(/-f(?:no-)?warn-|-Wnot\b/)

    out = cabal ? cabal_text(text, names, renamed) : haskell_text(text, names, renamed)
    drop_marked_lines(out)
  end

  # ---- Haskell sources -------------------------------------------------

  # The pragma name is case-insensitive to GHC, so {-# Language ... #-} too.
  PRAGMA = /(\{-#\s*)(LANGUAGE|OPTIONS_GHC|OPTIONS)\b(.*?)#-\}/mi

  def haskell_text(text, names, renamed)
    text.gsub(PRAGMA) do
      whole, opener, kind, body = Regexp.last_match(0), Regexp.last_match(1), Regexp.last_match(2), Regexp.last_match(3)
      # An empty pragma, which may sit in a string or a comment, is not ours.
      next whole if body.strip.empty?

      language = kind.casecmp?('LANGUAGE')
      new_body = rewrite(body, names, renamed, flags: !language)
      if new_body.nil? then MARK
      elsif new_body == body then whole
      else "#{opener}#{kind}#{new_body}#-}"
      end
    end
  end

  # Renames the aliases in a list of names or of -X flags, then drops the
  # removed names and the aliases whose current name was already there.
  # Returns nil when nothing is left.
  def rewrite(body, names, renamed, flags:)
    # A name starts at a word boundary, a flag at its -X.
    prefix = flags ? '-X' : ''
    open = flags ? '-X' : '\b'
    drop = names.dup
    renamed.each do |old, new|
      body = body.gsub(/#{open}(No)?#{old}\b/) do
        polarity = Regexp.last_match(1)
        if body.match?(/#{open}#{polarity}#{new}\b/)
          drop << "#{polarity}#{old}"
          "#{prefix}#{polarity}#{old}"
        else
          "#{prefix}#{polarity}#{new}"
        end
      end
    end
    flags ? drop_flags(body, drop) : drop_names(body, drop)
  end

  # Removes the names, in either polarity, from a comma-separated list
  # that may span lines. Returns nil when nothing is left.
  def drop_names(body, names)
    pats = names.map { |n| /\b(No)?#{n}\b/ }.select { |p| body.match?(p) }
    return body if pats.empty?

    lines = body.split("\n", -1)
    first_was_blank = lines.first.match?(/\A\s*\z/)
    lines = lines.each_with_index.map do |line, i|
      # A name may be repeated in one pragma (wizards lists
      # FlexibleInstances twice), so drop every occurrence.
      pats.each { |p| line = drop_token(line, p) while line.match?(p) }
      # A continuation line left blank goes; the first line is the one
      # carrying the pragma opener and the last the closer, so they stay.
      line.match?(/\A\s*\z/) && i.positive? && i < lines.size - 1 ? nil : line
    end.compact
    if lines.size > 1 && !first_was_blank && lines.first.match?(/\A\s*\z/)
      lines.shift
      lines[0] = ' ' + lines[0].lstrip
    end
    body = lines.join("\n")
    body = body.gsub(/,\s*,/, ',').sub(/\A\s*,/, '').sub(/,\s*\z/, ' ')
    return nil if body.match?(/\A\s*\z/)

    # The body follows the pragma or field name directly: keep it separated.
    body.start_with?(' ', "\t", "\n") ? body : ' ' + body
  end

  # Removes one name (and a neighbouring comma) from one line.
  def drop_token(line, pat)
    if line.match?(/,\s*#{pat.source}(?=\s*(,|\z))/)
      line.sub(/\s*,\s*#{pat.source}(?=\s*(,|\z))/, '')
    elsif line.match?(/#{pat.source}\s*,/)
      line.sub(/#{pat.source}\s*,\s*/, '')
    else
      line.sub(/[ \t]*#{pat.source}/, '')
    end
  end

  # Removes -XName and -XNoName flags and the removed warning flags from an
  # OPTIONS body, and rewrites the old warning spellings. nil when nothing
  # is left.
  def drop_flags(body, names)
    names.each { |n| body = body.gsub(/\s*-X(No)?#{n}\b/, '') }
    body = body.gsub(REMOVED_WARNING_FLAG, '')
    body = body.gsub(OLD_SPELLING) { "-W#{Regexp.last_match(1) ? 'no-' : ''}#{Regexp.last_match(2)}" }
    RENAMED_WARNINGS.each do |old, new|
      body = body.gsub(/-W(no-|error=|warn=|no-error=)?#{old}\b/) { "-W#{Regexp.last_match(1)}#{new}" }
    end
    body = body.gsub(/-Wnot\b/, '-w')
    body.match?(/\A\s*\z/) ? nil : body
  end

  # ---- cabal files -------------------------------------------------------

  FIELDS = /\A([ \t]*)(default-extensions|other-extensions|extensions|ghc-options)[ \t]*:/i

  def cabal_text(text, names, renamed)
    lines = text.split("\n", -1)
    out = []
    i = 0
    while i < lines.size
      m = lines[i].match(FIELDS)
      unless m
        out << lines[i]
        i += 1
        next
      end
      indent = m[1].size
      j = i + 1
      j += 1 while j < lines.size && (lines[j].match?(/\A\s*\z/) || lines[j][/\A[ \t]*/].size > indent)
      j -= 1 while j - 1 > i && lines[j - 1].match?(/\A\s*\z/)
      field = lines[i...j]
      value_start = m[0].size
      head = field[0][0, value_start]
      body = ([field[0][value_start..]] + field[1..]).join("\n")
      new_body = rewrite(body, names, renamed, flags: m[2].casecmp?('ghc-options'))
      if new_body.nil?
        # nothing left in the field
      elsif new_body == body
        out.concat(field)
      else
        out.concat((head + new_body).split("\n", -1))
      end
      i = j
    end
    out.join("\n")
  end

  # ---- shared --------------------------------------------------------------

  # Drops lines that held only a removed pragma (a bird track may remain).
  def drop_marked_lines(text)
    return text unless text.include?(MARK)

    text.split("\n", -1).reject { |l| l.match?(/\A[ \t]*>?[ \t]*(#{Regexp.escape(MARK)}[ \t]*)+\z/) }
        .map { |l| l.gsub(MARK, '') }.join("\n")
  end
end
