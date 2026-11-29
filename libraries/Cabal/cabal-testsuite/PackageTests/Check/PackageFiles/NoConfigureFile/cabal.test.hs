import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- No `configure` script.
main = cabalTest $
  fails $ cabal "check" []
