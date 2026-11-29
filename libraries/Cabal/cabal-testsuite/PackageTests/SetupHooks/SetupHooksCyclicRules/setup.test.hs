import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude
main = setupTest $ do
  setup "configure" []
  fails $ setup "build" []
