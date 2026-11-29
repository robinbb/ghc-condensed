import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- Do not warn on non-existant directory if it is absolute.
main = cabalTest $
  cabal "check" []
