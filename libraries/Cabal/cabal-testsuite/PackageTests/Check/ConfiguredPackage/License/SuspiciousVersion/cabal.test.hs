import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- Suspicious license version.
main = cabalTest $
  cabal "check" []
