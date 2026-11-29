import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- Points to dist.
main = cabalTest $
  fails $ cabal "check" []
