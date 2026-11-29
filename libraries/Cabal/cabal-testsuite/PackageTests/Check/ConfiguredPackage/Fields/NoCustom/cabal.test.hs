import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- No custom-setup with build-type: simple.
main = cabalTest $
  fails $ cabal "check" []
