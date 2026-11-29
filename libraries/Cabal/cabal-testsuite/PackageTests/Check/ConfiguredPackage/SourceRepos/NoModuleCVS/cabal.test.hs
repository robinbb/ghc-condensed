import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- No `module` (CVS only).
main = cabalTest $
  fails $ cabal "check" []
