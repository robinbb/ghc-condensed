import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- Warns (but does not error) when an ignore option is not recognised.
main = cabalTest $ cabal "check" ["--ignore=foo"]
