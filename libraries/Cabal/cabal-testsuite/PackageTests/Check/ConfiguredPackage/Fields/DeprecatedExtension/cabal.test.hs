import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- Deprecated extension.
main = cabalTest $
  cabal "check" []
