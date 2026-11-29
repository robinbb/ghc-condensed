import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- `check` should not be confused by an user flag.
main = cabalTest $
  fails $ cabal "check" []
