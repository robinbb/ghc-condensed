import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- `signatures` field used with cabal-version < 2.0
main = cabalTest $
  cabal "check" []
