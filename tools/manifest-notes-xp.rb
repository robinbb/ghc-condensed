#!/usr/bin/env ruby
# frozen_string_literal: true
# Adds the note for this removal to the `patched` field of every manifest
# entry whose package (its path, or a same-version copy of it under
# projects/*/vendored/) the removal of head, tail, init and last edited,
# in the manifest's own style (a "Later hunk:" sentence appended to an
# existing field, a new folded field otherwise). A few packages get a
# sentence of their own for a hand edit.
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
Dir.chdir(ROOT)
NOTE = "this compiler's base has no head, tail, init or last, so their uses are written with Data.List.NonEmpty through nonEmpty, the error written out, and the -Wno-x-partial flags go with the category"
SPECIAL = {
  'alex' => "; Scan.x is edited by hand (its LINE pragmas do not place its sites) and the checked-in Parser.hs and Scan.hs copies the same way",
  'happy-lib' => "; HappyTemplate.hs matches the catch frames instead of taking their head and tail, the generated happyReport drops the token with drop 1 (ProduceCode.lhs), and the checked-in frontend parsers carry the same template text",
  'happy' => "; the checked-in parsers carry the edited template text",
  'haskell-src-exts' => "; the grammar InternalParser.ly is edited by hand",
  'ShellCheck' => "; Analytics.hs names Prelude.error at the one site inside a function that binds its own error, and ShellSupport.hs imports error, since ShellCheck.Prelude is not a prelude",
  'semigroupoids' => "; Data.Functor.Extend composes through Control.Category's (.)",
  'protolude' => "; Protolude.Unsafe imports fromString for the literal under OverloadedStrings",
  'purescript' => "; CST.Positions imports fromString for the literal under OverloadedStrings",
  'filepath' => '',
  'base-compat' => '; Prelude.Compat no longer re-exports the four',
  'basement' => "; Basement.Sized.List's unsnoc and init go through nonEmpty with the error written out",
  'resolv' => '',
}
changed = `git diff --name-only -- external-packages`.split("\n").map { |f| f.sub('external-packages/', '') }
text = File.read('external-packages/manifest.yaml')
blocks = text.split(/(?=^- name: )/)
out = []
noted = 0
blocks.each do |b|
  unless b.start_with?('- name: ')
    out << b
    next
  end
  name = b[/\A- name: (\S+)/, 1]
  if b.gsub(/\s+/, ' ').include?('base has no head, tail, init or last')
    out << b
    next
  end
  path = b[/^  path: (\S+)/, 1]
  hit = path && changed.any? { |f| f.start_with?(path + '/') }
  copies = changed.any? { |f| f =~ %r{\Aprojects/[^/]+/vendored/#{Regexp.escape(name)}-\d} }
  unless hit || copies
    out << b
    next
  end
  note = NOTE + (SPECIAL[name] || '')
  note += ' (also its copies under projects/*/vendored/)' if copies && hit
  note = "copies of it under projects/*/vendored/: " + note unless hit
  words = note.split(' ')
  fold = lambda do |prefix, ws|
    lines = []
    cur = +''
    ws.each do |w|
      if cur.empty? then cur = w
      elsif (cur + ' ' + w).length > 72 then lines << cur; cur = w
      else cur << ' ' << w
      end
    end
    lines << cur
    lines.map { |l| "#{prefix}#{l}\n" }.join
  end
  if b =~ /^  patched: >-\n((?:    .*\n)+)/
    old = Regexp.last_match(0)
    body = Regexp.last_match(1).split("\n").map(&:strip).join(' ')
    new = "  patched: >-\n" + fold.call('    ', (body + ' Later hunk: ' + note + '.').split(' '))
    b = b.sub(old, new)
  else
    b = b.sub(/\z/, '') # append at the end of the block
    b = b.rstrip + "\n  patched: >-\n" + fold.call('    ', (note + '.').split(' '))
    b += "\n" unless b.end_with?("\n")
  end
  out << b
  noted += 1
end
File.write('external-packages/manifest.yaml', out.join)
puts "#{noted} entries noted"
