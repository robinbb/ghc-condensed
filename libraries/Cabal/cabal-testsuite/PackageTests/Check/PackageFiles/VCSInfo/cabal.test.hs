import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- Missing VCS info.
main = cabalTest $
  cabal "check" []
