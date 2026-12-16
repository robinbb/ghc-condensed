import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude
main = setupTest $
  withDirectory "pkg" $
  void $ setup' "configure" []
