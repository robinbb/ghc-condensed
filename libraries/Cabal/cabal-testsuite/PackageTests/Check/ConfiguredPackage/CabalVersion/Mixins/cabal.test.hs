import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- `mixins` need ≥2.0.
main = cabalTest $
  cabal "check" []
