import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- Path too long for .tar distribution.
main = cabalTest $ do
  fails $ cabal "check" []
