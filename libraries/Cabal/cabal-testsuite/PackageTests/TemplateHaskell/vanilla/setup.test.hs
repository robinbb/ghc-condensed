import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude
-- Test building a vanilla library/executable which uses Template Haskell
main = setupAndCabalTest $ setup_build []
