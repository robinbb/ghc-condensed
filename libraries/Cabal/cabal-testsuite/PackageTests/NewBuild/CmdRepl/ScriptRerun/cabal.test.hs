import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

main = cabalTest . void $ do
    void $ cabalWithStdin "v2-repl" ["script.hs"] ""
    cabalWithStdin "v2-repl" ["script.hs"] ""
