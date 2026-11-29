import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- Profiling flags unsuited for distribution.
main = cabalTest $
  cabal "check" []
