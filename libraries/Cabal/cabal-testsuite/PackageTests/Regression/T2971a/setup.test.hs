import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude
-- Test that we pick up include dirs from internal library
main = setupAndCabalTest $ setup_build []
