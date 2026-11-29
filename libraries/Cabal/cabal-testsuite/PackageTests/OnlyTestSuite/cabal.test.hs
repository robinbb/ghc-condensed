import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude
main = setupAndCabalTest $ do
  withPackageDb $ do
    setup "configure" []
    setup "build" []
    setup "copy" []
