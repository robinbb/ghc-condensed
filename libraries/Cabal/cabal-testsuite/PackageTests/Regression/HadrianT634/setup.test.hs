import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude
import Test.Cabal.Script
main = setupTest $
  withDirectory "pkg" $
  void $ setup' "configure" []
