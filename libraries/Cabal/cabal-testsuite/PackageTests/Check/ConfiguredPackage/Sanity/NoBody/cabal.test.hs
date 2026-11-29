import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- No exec, library, test or benchmark.
main = cabalTest $
  fails $ cabal "check" []
