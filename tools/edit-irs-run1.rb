#!/usr/bin/env ruby
# frozen_string_literal: true
# Fixes after the first build-and-test run of the incomplete-record-selectors
# deletion: the sites the run found (ghc-heap's tso_and_stack_closures,
# which the sweep could not typecheck alone; language-javascript's happy
# grammar, both copies, invisible to the measurement build under happy's
# -w pragma), the rsBody' helper that leaked through Happstack.Server's
# re-export of Validation, and the manifest notes. Exact-string edits;
# aborts on the first miss.
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
Dir.chdir(ROOT)

def edit(path)
  src = File.read(path)
  out = yield src.dup, path
  abort "#{path}: unchanged" if out == src
  File.write(path, out)
  puts "edited #{path}"
end

def replace_once(src, old, new, path)
  n = src.scan(old).size
  abort "#{path}: #{n} matches for #{old.lines.first.inspect}" unless n == 1
  src.sub(old) { new }
end

# ---- ghc-heap: tso_and_stack_closures ---------------------------------------
edit('libraries/ghc-heap/tests/tso_and_stack_closures.hs') do |src, path|
  old = <<-'EOS'
    assertEqual (getClosureType tso) TSO
    assertEqual (what_next tso) ThreadRunGHC
    assertEqual (why_blocked tso) NotBlocked
    assertEqual (saved_errno tso) 0
    forM_ (flags tso) $ \flag -> case flag of
        TsoFlagsUnknownValue _ -> error $ "Unknown flag: " ++ show flag
        _ | flag `elem`
            [ TsoLocked
            , TsoBlockx
            , TsoStoppedOnBreakpoint
            , TsoSqueezed
            ] -> error $ "Unexpected flag: " ++ show flag
        _ -> return ()

    assertEqual (getClosureType stack) STACK

#if defined(PROFILING)
    let costCentre = ccs_cc <$> (cccs =<< prof tso)
  EOS
  new = <<-'EOS'
    assertEqual (getClosureType tso) TSO
    -- A selector of a field that only a TSO closure has is an error in
    -- this compiler: the fields are matched.
    case tso of
      TSOClosure { what_next = next, why_blocked = blocked,
                   saved_errno = errno, flags = tsoFlags } -> do
        assertEqual next ThreadRunGHC
        assertEqual blocked NotBlocked
        assertEqual errno 0
        forM_ tsoFlags $ \flag -> case flag of
            TsoFlagsUnknownValue _ -> error $ "Unknown flag: " ++ show flag
            _ | flag `elem`
                [ TsoLocked
                , TsoBlockx
                , TsoStoppedOnBreakpoint
                , TsoSqueezed
                ] -> error $ "Unexpected flag: " ++ show flag
            _ -> return ()
      _ -> error $ "Not a TSO closure: " ++ show tso

    assertEqual (getClosureType stack) STACK

#if defined(PROFILING)
    let costCentre = ccs_cc <$> (cccs =<< prof' tso)
  EOS
  src = replace_once(src, old, new, path)
  # The SCC pragma sits at line 32 since the import rewriting of
  # 2026-11-26; the expectation said 33 (the test's known failure).
  src = replace_once(src, '(Just "tso_and_stack_closures.hs:33:48-80")',
                     '(Just "tso_and_stack_closures.hs:32:48-80")', path)
  old = <<-'EOS'
getClosureType :: GenClosure b -> ClosureType
getClosureType = tipe . info
  EOS
  new = <<-'EOS'
getClosureType :: GenClosure b -> ClosureType
getClosureType = tipe . info'

-- The selectors of fields that not every closure has, written out: a
-- selector applied where it may fail is an error in this compiler.
info' :: GenClosure b -> StgInfoTable
info' c = case c of
    IntClosure {} -> noInfo
    WordClosure {} -> noInfo
    Int64Closure {} -> noInfo
    Word64Closure {} -> noInfo
    AddrClosure {} -> noInfo
    FloatClosure {} -> noInfo
    DoubleClosure {} -> noInfo
    UnknownTypeWordSizedPrimitive {} -> noInfo
    _ -> info c
  where
    noInfo = error "No match in record selector info"

#if defined(PROFILING)
prof' :: GenClosure b -> Maybe StgTSOProfInfo
prof' TSOClosure { prof = p } = p
prof' _ = error "No match in record selector prof"
#endif
  EOS
  replace_once(src, old, new, path)
end

# ---- happstack-server: Validation exports everything it defines -----------
edit('external-packages/vendored/happstack-server/src/Happstack/Server/Validation.hs') do |src, path|
  old = <<-'EOS'
      showLines string = column : zipWith (\n -> \l  -> show n ++ " " ++ (L.unpack l)) [1::Integer ..] (L.lines string)

-- A selector of a field that a file response lacks is an error in this
-- compiler: the body of an in-memory response, written out.
rsBody' :: Response -> L.ByteString
rsBody' (Response { rsBody = b }) = b
rsBody' (SendFile {}) = error "No match in record selector rsBody"
  EOS
  new = <<-'EOS'
      showLines string = column : zipWith (\n -> \l  -> show n ++ " " ++ (L.unpack l)) [1::Integer ..] (L.lines string)
      -- A selector of a field that a file response lacks is an error in
      -- this compiler: the body of an in-memory response, written out.
      -- Local, since this module exports everything it defines.
      rsBody' :: Response -> L.ByteString
      rsBody' (Response { rsBody = b }) = b
      rsBody' (SendFile {}) = error "No match in record selector rsBody"
  EOS
  replace_once(src, old, new, path)
end

# ---- language-javascript: the grammar's token literals ---------------------
%w[external-packages/vendored/language-javascript
   external-packages/projects/purescript/vendored/language-javascript-0.7.0.0].each do |dir|
  token_src = File.read(File.join(dir, 'src/Language/JavaScript/Parser/Token.hs'))
  decl = token_src[/^data Token\b.*?^\s*deriving/m] or abort "#{dir}: no Token declaration"
  cons = decl.split(/^\s*[=|]\s+(?=[A-Z])/).drop(1)
  with_literal = cons.select { |c| c =~ /\btokenLiteral\s*::/ }.map { |c| c[/\A[A-Za-z0-9_]+/] }
  abort "#{dir}: too few literal constructors" if with_literal.size < 50
  edit(File.join(dir, 'src/Language/JavaScript/Parser/Grammar7.y')) do |src, path|
    n = src.scan('tokenLiteral $').size
    abort "#{path}: #{n} tokenLiteral sites, expected 13" unless n == 13
    src = src.gsub('tokenLiteral $') { "tokenLiteral' $" }
    anchor = "mkJSAnnot a = AST.JSAnnot (tokenSpan a) (tokenComment a)\n"
    helper = +"\n-- A selector of a field that the punctuation tokens lack is an error in\n" \
             "-- this compiler: the literal of a token, written out.\n" \
             "tokenLiteral' :: Token -> String\n" \
             "tokenLiteral' tok = case tok of\n"
    with_literal.each { |c| helper << "    #{c} { tokenLiteral = l } -> l\n" }
    helper << "    _ -> error \"No match in record selector tokenLiteral\"\n"
    replace_once(src, anchor, anchor + helper, path)
  end
  puts "  #{with_literal.size} constructors with a literal"
end

# ---- manifest notes --------------------------------------------------------
edit('external-packages/manifest.yaml') do |src, path|
  old = "    deliberate exception to the no-modification rule: an unused package is an error in this compiler, so the library loses mtl, which no module of it imports; the PureScript copy carries the same edit\n- name: magic\n"
  new = "    deliberate exception to the no-modification rule: an unused package is an error in this compiler, so the library loses mtl, which no module of it imports; the PureScript copy carries the same edit\n" \
        "    Later hunk: a record selector applied where it may fail is an error in this compiler, so the grammar's actions take a token's literal through tokenLiteral', written out in Grammar7.y with an error alternative for the punctuation tokens; the PureScript copy carries the same edit\n" \
        "- name: magic\n"
  src = replace_once(src, old, new, path)
  old = 'out as primed total functions with an error alternative for the other kind of response, and the ten sites use them'
  new = 'out as primed total functions with an error alternative for the other kind of response, and the ten sites use them (where-bound in Validation, which has no export list and is re-exported by Happstack.Server, where it clashed with happstack-fastcgi\'s own)'
  replace_once(src, old, new, path)
end
