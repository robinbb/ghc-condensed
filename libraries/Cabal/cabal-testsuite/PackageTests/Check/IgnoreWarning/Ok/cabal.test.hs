import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- Should ignore warnings if instructed so.
main = cabalTest $ cabal "check" ["--ignore=short-description"]
