import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- Unbounded with internal dependency: do not warn.
main = cabalTest $
  cabal "check" []
