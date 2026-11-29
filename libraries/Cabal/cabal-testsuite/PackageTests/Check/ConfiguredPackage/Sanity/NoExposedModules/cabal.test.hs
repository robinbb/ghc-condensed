import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- No exposed modules.
main = cabalTest $
  cabal "check" []
