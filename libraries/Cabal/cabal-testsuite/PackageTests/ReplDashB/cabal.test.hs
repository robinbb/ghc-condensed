import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

main = do
  cabalTest $ do
    void $ cabal' "clean" []
    res <- cabalWithStdin "v2-repl" ["-b", "containers"] ":m +Data.Map\n:t fromList"
    assertOutputContains "fromList :: Ord k => [(k, a)] -> Map k a" res

