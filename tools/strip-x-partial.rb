#!/usr/bin/env ruby
# frozen_string_literal: true
# Removes every spelling of the x-partial warning flag (-Wx-partial,
# -Wno-x-partial, -Werror=x-partial, -Wwarn=x-partial, -Wno-error=x-partial)
# from OPTIONS_GHC pragmas, cabal ghc-options, all.T flags, GHCi scripts
# and Makefiles of the tree and the corpus: the category no longer exists
# (no pragma defines it) and the flag controls nothing. A pragma or a
# `:set` left empty goes. Lists the files it changed.
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
Dir.chdir(ROOT)
files = `rg -l -- '-W(no-|error=|warn=|no-error=)?x-partial' --glob '!external-packages/dist/**' --glob '!_build-*/**' --glob '!hadrian/**' --glob '!DELETED-*.md' --glob '!CLAUDE.md' .`.split("\n")
FLAG = /\s*-W(?:no-|error=|warn=|no-error=)?x-partial(?=[\s"'\]#)]|$)/
files.each do |f|
  s = File.read(f)
  t = s.gsub(FLAG, '')
  t = t.gsub(/^\{-#\s*OPTIONS_GHC\s*#-\}\n/, '')
  t = t.gsub(/^:set\s*\n/, '')
  t = t.gsub(/ghc-options:\s*\n/, '')
  next if t == s
  File.write(f, t)
  puts f
end
