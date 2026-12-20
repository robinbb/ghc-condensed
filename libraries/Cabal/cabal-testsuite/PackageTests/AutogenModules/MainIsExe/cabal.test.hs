import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

main = cabalTest $ do
    build <- fails $ cabal' "build" []
    assertOutputContains "can't find source for MyDummy" build
    return ()
