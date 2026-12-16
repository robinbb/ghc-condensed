import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

main = cabalTest . void $ do
    void $ cabal' "v2-build" ["script.hs"]
    cabalWithStdin "v2-repl" ["script.hs"] ""
