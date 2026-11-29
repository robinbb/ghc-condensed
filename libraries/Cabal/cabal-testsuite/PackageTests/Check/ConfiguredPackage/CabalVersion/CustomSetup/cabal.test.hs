import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- `custom-setup` on ≥1.24.
main = cabalTest $
  cabal "check" []
