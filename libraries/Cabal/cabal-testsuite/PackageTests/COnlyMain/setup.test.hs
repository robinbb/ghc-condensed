import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude
-- Test building an executable whose main() function is defined in a C
-- file
main = setupAndCabalTest $ setup_build []
