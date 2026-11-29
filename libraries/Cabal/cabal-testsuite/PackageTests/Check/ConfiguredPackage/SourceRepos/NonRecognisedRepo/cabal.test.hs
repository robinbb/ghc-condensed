import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- Non-regonised (head, this, etc.) repo.
main = cabalTest $
  fails $ cabal "check" []
