#!/usr/bin/env ruby
# frozen_string_literal: true
# The corpus packages the missing-methods strip touched, and the three
# the logs showed, typechecked against the last dist with the flag
# forced on the still-flagged compiler. Run inside nix develop from the
# repository root; the output goes to stdout.
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
Dir.chdir(ROOT)
DIST = 'external-packages/dist/cd0fd4dd600e'
%w[weeder:test:weeder-test skylighting-core missingh servant servant-client-core Crypto turtle
   network-info monad-logger th-compat].each do |spec|
  puts "=== #{spec}"
  $stdout.flush
  system('ruby', 'external-packages/typecheck.rb', DIST, '-', spec, '-Wmissing-methods')
  puts "exit #{$?.exitstatus}"
  $stdout.flush
end
