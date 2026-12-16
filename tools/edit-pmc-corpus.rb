#!/usr/bin/env ruby
# frozen_string_literal: true
# The corpus sites the tier runs found over the model limit (10,000):
# texmath's Typst writer, whose where-bound matchedPair inherited writeExp's
# uncovered set (lifted to the top level) and whose writeExp needs about
# 100,000 models (a pragma); ShellCheck's bashism, whose string literals
# in view and constructor patterns the checker expands per character
# (equality guards instead). The manifest notes each. Exact-string edits;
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

# Append a "Later hunk" note to a manifest entry's patched field, creating
# the field for an entry without one.
def note(src, name, text)
  start = src.index("- name: #{name}\n") or abort "manifest: no entry #{name}"
  stop = src.index("\n- name: ", start + 1)
  stop = stop ? stop + 1 : src.size
  entry = src[start...stop]
  entry2 = if entry.include?("  patched: >-\n")
             entry.rstrip + "\n    Later hunk: #{text}\n"
           else
             entry.rstrip + "\n  patched: >-\n    deliberate exception to the no-modification rule: #{text}\n"
           end
  src[0...start] + entry2 + src[stop..]
end

# ---- texmath -----------------------------------------------------------------
edit('external-packages/texmath/src/Text/TeXMath/Writers/Typst.hs') do |src, path|
  old = "{-# LANGUAGE GeneralizedNewtypeDeriving, ViewPatterns, GADTs, OverloadedStrings #-}\n"
  new = old + <<-'EOS'
-- The pattern-match checker needs about 100,000 models for writeExp, whose
-- equations match string literals (expanded per character) under nested
-- constructors. A match over -fmax-pmcheck-models is an error in this
-- compiler (the default is 10,000), so the module raises the limit.
{-# OPTIONS_GHC -fmax-pmcheck-models=100000 #-}
  EOS
  src = replace_once(src, old, new, path)
  old = <<-'EOS'
        renderSymbol e = fromMaybe (esc e) (M.lookup e typstSymbolMap)
        matchedPair "(" ")" = True
        matchedPair "[" "]" = True
        matchedPair "{" "}" = True
        matchedPair _ _ = False
        body = T.unwords (map fromDelimited es)
  EOS
  new = <<-'EOS'
        renderSymbol e = fromMaybe (esc e) (M.lookup e typstSymbolMap)
        body = T.unwords (map fromDelimited es)
  EOS
  src = replace_once(src, old, new, path)
  old = "writeExp :: Exp -> Text\n"
  new = <<-'EOS'
-- Top-level, not where-bound in writeExp's delimiter equation: there it
-- inherited that equation's uncovered set, far over -fmax-pmcheck-models
-- (an error in this compiler).
matchedPair :: Text -> Text -> Bool
matchedPair "(" ")" = True
matchedPair "[" "]" = True
matchedPair "{" "}" = True
matchedPair _ _ = False

writeExp :: Exp -> Text
  EOS
  replace_once(src, old, new, path)
end

# ---- ShellCheck --------------------------------------------------------------
edit('external-packages/shellcheck/src/ShellCheck/Checks/ShellSupport.hs') do |src, path|
  src = replace_once(src, "    bashism (T_SimpleCommand id _ [asStr -> Just \"test\", lhs, asStr -> Just op, rhs]) =\n",
                     "    bashism (T_SimpleCommand id _ [cmd, _, opw, _])\n        | asStr cmd == Just \"test\", Just op <- asStr opw =\n", path)
  src = replace_once(src, "    bashism (T_SimpleCommand id _ [asStr -> Just \"test\", asStr -> Just op, _]) =\n",
                     "    bashism (T_SimpleCommand id _ [cmd, opw, _])\n        | asStr cmd == Just \"test\", Just op <- asStr opw =\n", path)
  src = replace_once(src, "    bashism (TA_Binary id \"**\" _ _) = warnMsg id 3019 \"exponentials are\"\n",
                     "    bashism (TA_Binary id op _ _) | op == \"**\" = warnMsg id 3019 \"exponentials are\"\n", path)
  src = replace_once(src, "    bashism (T_FdRedirect id \"&\" (T_IoFile _ (T_Greater _) _)) =\n",
                     "    bashism (T_FdRedirect id fd (T_IoFile _ (T_Greater _) _)) | fd == \"&\" =\n", path)
  src = replace_once(src, "    bashism t@(T_Pipe id \"|&\") =\n",
                     "    bashism t@(T_Pipe id p) | p == \"|&\" =\n", path)
  old = "    bashism (T_ProcSub id _ _) = warnMsg id 3001 \"process substitution is\"\n"
  new = <<-'EOS' + old
    -- The string literals of bashism's patterns are compared in guards:
    -- the pattern-match checker expands a string literal pattern per
    -- character, and under the view patterns the table needed more
    -- models than -fmax-pmcheck-models allows, an error in this compiler.
  EOS
  replace_once(src, old, new, path)
end

# ---- manifest ----------------------------------------------------------------
edit('external-packages/manifest.yaml') do |src, _path|
  src = note(src, 'texmath', "a match over -fmax-pmcheck-models is an error in this compiler, so Text.TeXMath.Writers.Typst lifts matchedPair out of writeExp's where (it inherited the equation's uncovered set) and raises the limit to 100,000 with an OPTIONS_GHC pragma for writeExp")
  note(src, 'ShellCheck', "a match over -fmax-pmcheck-models is an error in this compiler, so ShellCheck.Checks.ShellSupport's bashism compares the string literals of five patterns in guards, which the checker expanded per character")
end
