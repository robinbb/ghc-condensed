import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude
main = setupAndCabalTest $ do
    withPackageDb $ do
        setup_install ["goodexe"]
        runExe' "goodexe" [] >>= assertOutputContains "OK"
