import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

main = setupAndCabalTest $ recordMode DoNotRecord $ do
  setup "configure" []
  setup "build" []
