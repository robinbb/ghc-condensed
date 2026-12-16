import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude
-- Test that executable recompilation works
-- https://github.com/haskell/setup/issues/3294
main = setupAndCabalTest $ do
    withDelay $ do
        writeSourceFile "Main.hs" "import Prelude\nmain = putStrLn \"aaa\""
        setup "configure" []
        setup "build" []
        runExe' "T3294" [] >>= assertOutputContains "aaa"
        delay
        writeSourceFile "Main.hs" "import Prelude\nmain = putStrLn \"bbb\""
        setup "build" []
        runExe' "T3294" [] >>= assertOutputContains "bbb"
