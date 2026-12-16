#!/usr/bin/env ruby
# frozen_string_literal: true
# Removes head, tail, init and last from the hiding clauses hiding-scan.rb
# lists. A module only this compiler builds just loses the names; a module
# the bootstrap compiler builds too, whose base still has the four, keeps
# the old clause under `#if MIN_VERSION_base(4,23,0) .. #else .. #endif`
# when the module defines or imports its own (CPP added if missing).
# Usage: hiding-fix.rb [--cpp FILE...] FILE... (--cpp before the files that
# need the conditional form).
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
Dir.chdir(ROOT)
NAMES = %w[head tail init last]
cpp = ARGV.index('--cpp')
cpp_files = cpp ? ARGV[(cpp + 1)..] : []
plain_files = cpp ? ARGV[0...cpp] : ARGV
def fix(f, conditional)
  s = File.binread(f); s.force_encoding('UTF-8'); s.force_encoding('ISO-8859-1') unless s.valid_encoding?
  out = +''
  pos = 0
  n = 0
  s.scan(/^(>\s*|\s*)import\b[^\n]*?\bhiding\s*\(/m) do
    start = Regexp.last_match.begin(0)
    i = Regexp.last_match.end(0)
    depth = 1
    j = i
    while j < s.length && depth > 0
      depth += 1 if s[j] == '('
      depth -= 1 if s[j] == ')'
      j += 1
    end
    stmt = s[start...j]
    items_text = s[i...(j - 1)]
    items = items_text.gsub(/--[^\n]*/, '').gsub(/\([^()]*\)/, '').split(',').map(&:strip)
    next if (items & NAMES).empty?
    # drop the names, with the comma that follows (or precedes the last)
    new_items = items_text.dup
    NAMES.each do |nm|
      new_items = new_items.gsub(/(?<![\w'.])#{nm}(?![\w'])\s*,[ \t]*\n?[ \t]*/, '')
      new_items = new_items.gsub(/,\s*(?<![\w'.])#{nm}(?![\w'])(?=\s*(--[^\n]*)?\s*\z)/, '')
      new_items = new_items.gsub(/\A\s*(?<![\w'.])#{nm}(?![\w'])\s*\z/, '')
    end
    new_stmt = s[start...i] + new_items + ')'
    new_stmt = new_stmt.sub(/\s*\bhiding\s*\(\s*\)\z/, '') # nothing left to hide
    out << s[pos...start]
    if conditional
      line_end = s.index("\n", j) || s.length
      rest_of_line = s[j...line_end]
      out << "#if MIN_VERSION_base(4,23,0)\n" << new_stmt << rest_of_line << "\n#else\n" \
          << "-- the bootstrap compiler's base still has the partial list functions\n" \
          << stmt << rest_of_line << "\n#endif"
      pos = line_end
    else
      out << new_stmt
      pos = j
    end
    n += 1
  end
  out << s[pos..]
  if conditional && out !~ /\{-#\s*LANGUAGE[^#]*\bCPP\b/
    out = "{-# LANGUAGE CPP #-}\n" + out
  end
  File.binwrite(f, out)
  puts "#{f}: #{n} clause(s)#{conditional ? ' under CPP' : ''}"
end
plain_files.each { |f| fix(f, false) }
cpp_files.each { |f| fix(f, true) }
