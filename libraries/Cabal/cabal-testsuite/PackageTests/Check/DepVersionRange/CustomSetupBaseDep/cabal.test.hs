import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- `custom-setup` bounds.
main = cabalTest $
  fails $ cabal "check" []
