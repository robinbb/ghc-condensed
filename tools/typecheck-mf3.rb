Dir.chdir('/home/anon/repos/robinbb/ghc-condensed')
D = 'external-packages/dist/8986c8a6fe11'
specs = [['-', 'shakespeare'], ['-', 'shakespeare:test:test'], ['-', 'happstack-server'], ['-', 'happstack-fastcgi'],
         ['-', 'happy-lib:lib:frontend'], ['cabal', 'happy-lib:lib:frontend'], ['libtests', 'happy-lib:lib:frontend'],
         ['purescript', 'happy-lib:lib:frontend'], ['-', 'shake:test:shake-test'], ['-', 'git-annex:exe:git-annex']]
specs.each do |project, spec|
  puts "== #{project} #{spec}"
  $stdout.flush
  system('ruby', 'external-packages/typecheck.rb', D, project, spec, '-Wmissing-fields')
end
