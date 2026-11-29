import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

import System.Directory (createDirectoryIfMissing)

-- Path too long for .tar distribution.
main = cabalTest $ do
  fails $ cabal "check" []
