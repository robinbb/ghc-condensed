#!/usr/bin/env ruby
# frozen_string_literal: true
# Removes the x-partial flag spellings from cabal files, project files,
# Makefiles and the like, token by token: a line left with only
# `ghc-options:` goes only when the next line is not its continuation
# (more indented), and line endings are kept. Files on the command line.
FLAG = /[ \t]*-W(?:no-|error=|warn=|no-error=)?x-partial(?=[ \t\r"'\]#)]|$)/
ARGV.each do |f|
  s = File.binread(f)
  lines = s.split(/(?<=\n)/)
  out = []
  lines.each_with_index do |l, i|
    t = l.gsub(FLAG, '')
    if t =~ /\A([ \t]*)ghc-options:[ \t]*\r?\n\z/ && t != l
      indent = Regexp.last_match(1).length
      nxt = lines[i + 1]
      next if nxt.nil? || nxt[/\A[ \t]*/].length <= indent # nothing follows: drop the empty field
    end
    out << t
  end
  t = out.join
  next if t == s
  File.binwrite(f, t)
  puts f
end
