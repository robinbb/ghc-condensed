import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude
-- Check that preprocessors (hsc2hs) are run
main = setupAndCabalTest $ setup_build ["--enable-tests", "--enable-benchmarks"]
