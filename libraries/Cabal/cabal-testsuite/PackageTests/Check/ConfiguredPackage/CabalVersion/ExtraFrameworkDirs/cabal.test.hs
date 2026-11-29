import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- `extra-framework-dirs` need ≥1.24. (just warning)
main = cabalTest $
  cabal "check" []
