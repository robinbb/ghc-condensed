import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- No `type`.
main = cabalTest $
  fails $ cabal "check" []
