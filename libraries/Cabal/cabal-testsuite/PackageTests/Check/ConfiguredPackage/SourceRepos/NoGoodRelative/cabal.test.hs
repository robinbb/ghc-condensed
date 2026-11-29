import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- `subdir` is not a good relative path.
main = cabalTest $
  fails $ cabal "check" []
