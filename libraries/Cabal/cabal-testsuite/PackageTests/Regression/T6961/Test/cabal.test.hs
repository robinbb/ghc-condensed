import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude
main = cabalTest $
  cabal "v2-build" ["all", "--dry-run", "--enable-tests"]
