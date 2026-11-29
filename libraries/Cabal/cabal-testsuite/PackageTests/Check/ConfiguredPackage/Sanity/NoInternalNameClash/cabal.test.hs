import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- Internal library / package name clash.
main = cabalTest $
  fails $ cabal "check" []
