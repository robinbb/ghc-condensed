import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- `source-repository` need ≥1.6.
main = cabalTest $
  fails $ cabal "check" []
