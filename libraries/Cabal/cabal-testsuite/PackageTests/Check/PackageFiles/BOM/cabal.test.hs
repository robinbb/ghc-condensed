import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- BOM at top of .cabal file.
main = cabalTest $
  fails $ cabal "check" []
