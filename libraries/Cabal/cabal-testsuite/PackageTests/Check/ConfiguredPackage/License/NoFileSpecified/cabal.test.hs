import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- `license-file` missing.
main = cabalTest $
  cabal "check" []
