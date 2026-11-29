import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- Debug flags are inappropriate for release.
main = cabalTest $
  fails $ cabal "check" []
