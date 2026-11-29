import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- Missing license file.
main = cabalTest $
  fails $ cabal "check" []
