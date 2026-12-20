import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude
main = cabalTest $ recordMode DoNotRecord $
  cabal "v1-install" []
