import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude
main = cabalTest $
    void $ fails (cabal' "v2-build" ["p"])

