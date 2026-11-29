import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- WError without -W/-Wall.
main = cabalTest $
  fails $ cabal "check" []
