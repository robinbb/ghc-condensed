import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude
-- Test that Paths module is generated and available for executables.
main = setupAndCabalTest $ setup_build []

