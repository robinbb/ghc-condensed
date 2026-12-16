#!/usr/bin/env ruby
# frozen_string_literal: true
# The manifest notes for the incomplete-record-selectors removal: a
# "Later hunk" line appended to each edited package's `patched` field, or
# a new field for a package without one. Text edits, so the file's shape
# is kept.
R = File.expand_path('..', __dir__)
M = File.join(R, 'external-packages', 'manifest.yaml')
text = File.read(M)
LEAD = 'a record selector applied where it may fail is an error in this compiler, so '
NOTES = {
  'aeson' => "Data.Aeson.TH and Data.Aeson.Types.FromJSON take the tag field name of a TaggedObject encoding through a local tagFieldName' written out with an error alternative; the cabal, libtests and PureScript copies carry the same edit",
  'QuickCheck' => "Test.QuickCheck.Features binds the failing labels and classes in the Failure alternative that uses them; the cabal, libtests and PureScript copies carry the same edit",
  'regex-tdfa' => "Text.Regex.TDFA.TNFA's acceptTrans takes the pattern's index through a case over the simple patterns with an error alternative; the cabal and PureScript copies carry the same edit",
  'HTTP' => "Network.TCP's connection fields (connHandle, connBuffer, connInput, connCloseEOF) and Network.HTTP.Auth's auNonce are written out as primed total functions with an error alternative for the other constructor, and the sites use them (the cabal project's copy)",
  'safecopy' => "Data.SafeCopy.SafeCopy's _code is written out as _code' with an error alternative for ConstructorCount, and the four sites use it",
  'SafeSemaphore' => "Control.Concurrent.FairRWLock's unRK and unWK are written out as unRK' and unWK' with an error alternative for the other kind, and the three sites use them",
  'cmdargs' => "System.Console.CmdArgs.Implicit.Local defines and exports the eight Flag_ fields the Implicit modules select as primed total functions with an error alternative for the other constructor, and the 25 sites use them",
  'yesod-form' => "Yesod.Form.Fields' olOptions and olReadExternal are written out as olOptions' and olReadExternal' with an error alternative for a grouped list, and the six sites use them",
  'git-annex' => "the partial fields of Command.DiffDriver's Req, Annex.Import's chunked contents, Assistant.Types.Changes' lockedDown, Git.Types' gitdir and worktree, P2P.Http.State's authenticationAllowed and Assistant.WebApp.RepoList's syncToggleLink (in the repolist template too) are written out as primed total functions with an error alternative, and Types.Difference's Eq instance and listDifferences apply the fields to the matched value instead of listing the selectors",
  'happstack-server' => "Happstack.Server.Internal.Types, Happstack.Server.Validation and the test suite write rsBody (and the tests sfFilePath) out as primed total functions with an error alternative for the other kind of response, and the ten sites use them",
  'happstack-fastcgi' => "Happstack.Server.FastCGI writes rsBody out as rsBody' with an error alternative for a file response, and its site uses it",
  'conduit-extra' => "the test suite's Data.Conduit.AttoparsecSpec writes errorPosition out as errorPosition' with an error alternative for DivergentParser, and its 14 sites use it",
  'xmlhtml' => "the test suite's DocumentTests writes elementTag, elementAttrs and elementChildren out as primed total functions with an error alternative and uses them at five sites, and drops the six assertions that the selectors are bottom on a text node and a comment, a test that cannot be written here",
  'persistent' => "Database.Persist.Sql.Util writes updateUpdate out as updateUpdate' with an error alternative for BackendUpdate, and its site uses it",
  'weeder' => "Weeder's getClassNames takes the class of an instance binding through a \\case with an error alternative",
  'hakyll' => "Hakyll.Main writes internal_links out as internal_links' with an error alternative for the other commands, and its site uses it"
}
NOTES.each do |name, note|
  i = text.index("\n- name: #{name}\n") or abort "no entry for #{name}"
  i += 1
  j = text.index("\n- name: ", i)
  j = j ? j + 1 : text.size
  entry = text[i...j] # the entry's lines, each with its newline
  line = "    Later hunk: #{LEAD}#{note}\n"
  if entry.include?("  patched: >-\n")
    k = entry.index("  patched: >-\n") + "  patched: >-\n".size
    blk = entry[k..].lines.take_while { |l| l.start_with?("    ") }.join
    entry = entry[0...(k + blk.size)] + line + entry[(k + blk.size)..]
  else
    abort "#{name}: no tests: line" unless entry =~ /^  tests: [^\n]*\n/
    entry = entry.sub(/^(  tests: [^\n]*\n)/) { "#{$1}  patched: >-\n    #{LEAD}#{note}\n" }
  end
  text = text[0...i] + entry + text[j..]
end
File.write(M, text)
puts "noted #{NOTES.size} packages"
