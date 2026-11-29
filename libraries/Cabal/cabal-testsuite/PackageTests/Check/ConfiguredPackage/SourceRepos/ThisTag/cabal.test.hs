import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- `tag` needed in `this` repos.
main = cabalTest $
  fails $ cabal "check" []
