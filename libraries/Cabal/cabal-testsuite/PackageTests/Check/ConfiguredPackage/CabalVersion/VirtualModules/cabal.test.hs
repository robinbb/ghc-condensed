import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- `virtual-modules` need ≥2.2.
main = cabalTest $
  cabal "check" []
