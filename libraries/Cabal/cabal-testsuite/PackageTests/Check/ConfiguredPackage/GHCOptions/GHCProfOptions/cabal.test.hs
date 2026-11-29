import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- Tricky option in `ghc-prof-options`.
main = cabalTest $
  fails $ cabal "check" []
