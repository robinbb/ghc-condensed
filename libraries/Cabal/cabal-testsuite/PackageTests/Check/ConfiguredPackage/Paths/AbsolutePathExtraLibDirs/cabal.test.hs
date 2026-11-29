import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- Absolute paths can be used in `extra-lib-dirs`.
main = cabalTest $
  cabal "check" []
