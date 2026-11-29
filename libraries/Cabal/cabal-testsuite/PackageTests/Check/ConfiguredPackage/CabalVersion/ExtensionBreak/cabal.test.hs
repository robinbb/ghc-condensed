import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- Some extension need ≥1.2.
main = cabalTest $
  fails $ cabal "check" []
