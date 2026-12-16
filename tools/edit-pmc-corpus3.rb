#!/usr/bin/env ruby
# frozen_string_literal: true
# pandoc, built for the first time once texmath passed: the HTML reader's
# closes, whose rules match Text literals on both arguments (expanded per
# character by the checker: more than 200,000 models, 12 GB), becomes one
# equation with a boolean guard per rule, in the same order; the Docx
# reader's elemToParPart' chain gets a pragma for the 20,000 models it
# needs. The manifest notes both. Exact-string edits; aborts on a miss.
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

copies = `git ls-files external-packages`.lines.map(&:strip).grep(%r{/Readers/HTML/Parsing\.hs\z})
# the git clone under pandoc/ is an unbuilt sibling; the sdist under vendored/pandoc is built
abort "copies of the HTML reader: #{copies.inspect}" unless copies.sort == %w[external-packages/pandoc/src/Text/Pandoc/Readers/HTML/Parsing.hs external-packages/vendored/pandoc/src/Text/Pandoc/Readers/HTML/Parsing.hs]

edit('external-packages/vendored/pandoc/src/Text/Pandoc/Readers/HTML/Parsing.hs') do |src, path|
  head = "closes :: Text -> Text -> Bool\n"
  start = src.index(head) or abort "#{path}: no closes"
  tail = "_ `closes` _ = False\n"
  stop = src.index(tail, start) or abort "#{path}: no catch-all"
  old = src[start...(stop + tail.size)]
  abort "#{path}: closes has #{old.lines.size} lines, expected 35 to 60" unless (35..60).cover?(old.lines.size)
  new = <<-'EOS'
closes :: Text -> Text -> Bool
-- One equation with a boolean guard per rule, the literals compared: the
-- pattern-match checker expands a string literal pattern per character,
-- and the rules as patterns needed more models than -fmax-pmcheck-models
-- allows, an error in this compiler.
t1 `closes` t2
  | t2 == "body" = False
  | t2 == "html" = False
  | t1 == "body" && t2 == "head" = True
  | t1 == "a" && t2 == "a" = True
  | t1 == "li" && t2 == "li" = True
  | t1 == "th" && t2 `elem` ["th","td"] = True
  | t1 == "td" && t2 `elem` ["th","td"] = True
  | t1 == "tr" && t2 `elem` ["th","td","tr","colgroup"] = True
  | t1 == "dd" && t2 `elem` ["dt", "dd"] = True
  | t1 == "dt" && t2 `elem` ["dt","dd"] = True
  | t1 == "rt" && t2 `elem` ["rb", "rt", "rtc"] = True
  | t1 == "col" && t2 == "col" = True
  | t1 == "colgroup" && t2 == "col" = True
  | t1 == "optgroup" && t2 == "optgroup" = True
  | t1 == "optgroup" && t2 == "option" = True
  | t1 == "option" && t2 == "option" = True
  -- https://html.spec.whatwg.org/multipage/syntax.html#optional-tags
  | t2 == "p" && t1 `elem` ["address", "article", "aside", "blockquote",
     "dir", "div", "dl", "fieldset", "footer", "form", "h1", "h2", "h3", "h4",
     "h5", "h6", "header", "hr", "main", "menu", "nav", "ol", "p", "pre", "section",
     "table", "ul"] = True
  | t2 == "meta" = True
  | t1 == "form" && t2 == "form" = True
  | t1 == "label" && t2 == "label" = True
  | t1 == "map" && t2 == "map" = True
  | t1 == "object" && t2 == "object" = True
  | t2 `elem` ["option","style","script","textarea","title"] = True
  | t2 == "select" && t1 /= "option" = True
  | t1 == "thead" && t2 == "colgroup" = True
  | t1 == "tfoot" && t2 `elem` ["thead","colgroup"] = True
  | t1 == "tbody" && t2 `elem` ["tbody","tfoot","thead","colgroup"] = True
  | t1 `elem` ["h1","h2","h3","h4","h5","h6","dl","ol","ul","table","div","main","p"] &&
    t2 `elem` ["h1","h2","h3","h4","h5","h6","p" ] = True -- not "div" or "main"
  | t1 `Set.member` blockTags &&
    t2 `Set.notMember` blockTags &&
    t2 `Set.notMember` eitherBlockOrInline = True
  | otherwise = False
  EOS
  # every literal and list of the original rules must reappear
  old.scan(/"[^"]*"/).uniq.each { |lit| abort "#{path}: #{lit} lost" unless new.include?(lit) }
  src[0...start] + new + src[(stop + tail.size)..]
end

edit('external-packages/vendored/pandoc/src/Text/Pandoc/Readers/Docx/Parse.hs') do |src, path|
  old = "{-# LANGUAGE OverloadedStrings #-}\n"
  new = old + <<-'EOS'
-- The pattern-match checker needs about 20,000 models for elemToParPart',
-- a chain of equations with several guards each. A match over
-- -fmax-pmcheck-models is an error in this compiler (the default is
-- 10,000), so the module raises the limit to what was measured.
{-# OPTIONS_GHC -fmax-pmcheck-models=20000 #-}
  EOS
  replace_once(src, old, new, path)
end

edit('external-packages/manifest.yaml') do |src, _path|
  note(src, 'pandoc', "a match over -fmax-pmcheck-models is an error in this compiler, so Text.Pandoc.Readers.HTML.Parsing's closes is one equation with a boolean guard per rule (its literal patterns were expanded per character by the checker) and Text.Pandoc.Readers.Docx.Parse raises the limit to 20,000 with an OPTIONS_GHC pragma for elemToParPart'")
end
