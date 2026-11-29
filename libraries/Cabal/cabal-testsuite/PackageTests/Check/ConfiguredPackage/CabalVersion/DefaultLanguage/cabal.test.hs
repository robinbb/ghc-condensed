import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- `default-language` need ≥1.10.
main = cabalTest $
  cabal "check" []
