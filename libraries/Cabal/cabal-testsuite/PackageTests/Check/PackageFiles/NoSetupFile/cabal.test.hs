import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- No Setup.hs/lhs.
main = cabalTest $
  fails $ cabal "check" []
