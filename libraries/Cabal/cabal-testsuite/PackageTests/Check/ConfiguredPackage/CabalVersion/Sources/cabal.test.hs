import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- `cmm-sources` and friends need ≥3.0.
main = cabalTest $
  cabal "check" []
