#!/usr/bin/env ruby
# frozen_string_literal: true
# Lists every import with a hiding clause naming head, tail, init or last
# in the sources Hadrian compiles (balanced parentheses, so a list with a
# T(..) item is read whole), with the package's stage: stage0 when the
# bootstrap compiler builds it too (its base still has the four names, so
# the clause must stay there under CPP), stage1 otherwise.
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
Dir.chdir(ROOT)
STAGE0 = %w[compiler ghc libraries/Cabal/Cabal libraries/Cabal/Cabal-syntax libraries/directory libraries/filepath
            libraries/file-io libraries/ghc-boot libraries/ghc-boot-th libraries/ghc-platform libraries/ghci
            libraries/haskeline libraries/hpc libraries/os-string libraries/process libraries/semaphore-compat
            libraries/time libraries/unix libraries/terminfo libraries/xhtml libraries/ghc-toolchain
            utils/haddock utils/ghc-pkg utils/hp2ps utils/hsc2hs utils/runghc utils/unlit utils/ghc-toolchain
            utils/genprimopcode utils/deriveConstants utils/genapply utils/hpc]
files = `git ls-files compiler ghc libraries utils`.split("\n").select { |f| f =~ /\.(hs|lhs|hsc|y|x)\z/ && !f.start_with?('libraries/Win32/') }
files.each do |f|
  s = File.binread(f); s.force_encoding('UTF-8'); s.force_encoding('ISO-8859-1') unless s.valid_encoding?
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
    items = s[i...(j - 1)].gsub(/--[^\n]*/, '').gsub(/\([^()]*\)/, '').split(',').map(&:strip)
    hit = items & %w[head tail init last]
    next if hit.empty?
    line = s[0...start].count("\n") + 1
    stage = STAGE0.any? { |p| f.start_with?(p + '/') } ? 'stage0' : 'stage1'
    puts "#{f}:#{line}\t#{stage}\t#{hit.join(',')}\t#{s[start...j].lines.size} lines"
  end
end
