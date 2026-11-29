import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- Missing `main-is`.
main = cabalTest $
  fails $ cabal "check" []
