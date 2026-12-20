import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- SetupHooks.hs is a valid setup script.
main = cabalTest $
  cabal "check" []
