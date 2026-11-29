import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- Language listed as extension.
main = cabalTest $
  fails $ cabal "check" []
