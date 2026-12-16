# Typecheck, with -Wmissing-fields forced, every corpus component the
# strip, the last run's logs or a -w pragma implicated.
Dir.chdir('/home/anon/repos/robinbb/ghc-condensed')
D = 'external-packages/dist/8986c8a6fe11'
specs = [['-', 'shakespeare'], ['-', 'shakespeare:test:test'], ['-', 'xml-hamlet'], ['-', 'yesod-core'],
         ['-', 'ghc-hs-meta'], ['-', 'cmdargs'], ['-', 'jmacro'], ['-', 'happstack-server'],
         ['-', 'hspec-discover'], ['-', 'happy-lib'], ['cabal', 'happy-lib'], ['libtests', 'happy-lib'],
         ['purescript', 'happy-lib'], ['cabal', 'ed25519'], ['-', 'shake:test:shake-test'],
         ['-', 'alex:exe:alex'], ['purescript', 'alex:exe:alex'], ['-', 'git-annex:exe:git-annex']]
specs.each do |project, spec|
  puts "== #{project} #{spec}"
  $stdout.flush
  system('ruby', 'external-packages/typecheck.rb', D, project, spec, '-Wmissing-fields')
end
