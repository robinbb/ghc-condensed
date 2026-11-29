import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- Invalid local paths.
main = cabalTest $
  fails $ cabal "check" []
