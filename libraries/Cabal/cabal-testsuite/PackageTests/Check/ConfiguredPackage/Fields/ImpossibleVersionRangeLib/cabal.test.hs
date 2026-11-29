import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- Impossible version range for internal library.
main = cabalTest $
  fails $ cabal "check" []
