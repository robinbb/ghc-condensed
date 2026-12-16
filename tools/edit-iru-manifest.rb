#!/usr/bin/env ruby
# frozen_string_literal: true
# The manifest's `patched` notes for the record-update edits: a hunk
# appended to each package's folded note (shake gets the field). The
# note block ends where the next line is less indented than its text.
ROOT = '/home/anon/repos/robinbb/ghc-condensed/external-packages'
Dir.chdir(ROOT)
NOTES = {
  'cmdargs' => 'Later hunk: a record update that may fail is an error in this compiler, so in Implicit.Local withFlagArg and withFlagFlag match the constructor they update and the two flag defaults are Flag_ applications, and in Implicit.Global assignCommon, changeBuiltin_ and toFlag update a flag after matching Flag_ and wrap builds one.',
  'shake' => 'Later hunk: a record update that may fail is an error in this compiler, so the two state lambdas of Development.Shake.Database match Open before updating it.',
  'happstack-server' => 'Later hunk: a record update that may fail is an error in this compiler, so Happstack.Server.Response.noContent updates a response after matching Response (a SendFile has no body).',
  'HTTP' => 'Later hunk: a record update that may fail is an error in this compiler, so the four connection updates of Network.TCP match the open connection first (the cabal project\'s copy).',
  'hledger-ui' => 'Later hunk: Hledger/UI/ErrorScreen.hs, RegisterScreen.hs and TransactionScreen.hs lose their -Wno-incomplete-record-updates pragma, a flag this compiler rejects (their updates are of one-constructor records).'
}
lines = File.read('manifest.yaml').lines
NOTES.each do |name, text|
  i = lines.index("- name: #{name}\n") or abort "no entry #{name}"
  j = (i + 1...lines.size).find { |k| lines[k].start_with?('- name: ') } || lines.size
  pi = (i...j).find { |k| lines[k].start_with?('  patched:') }
  wrapped = text.scan(/\S.{0,69}(?=\s|\z)/).map { |w| "    #{w.strip}\n" }
  if pi
    e = (pi + 1...j).find { |k| !lines[k].start_with?('    ') } || j
    lines.insert(e, *wrapped)
  else
    lines.insert(j, "  patched: >-\n", *wrapped)
  end
  puts "#{name}: noted"
end
File.write('manifest.yaml', lines.join)
