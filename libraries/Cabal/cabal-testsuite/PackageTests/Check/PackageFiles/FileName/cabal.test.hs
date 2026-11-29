import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- Mismatched package name/filename.
main = cabalTest $
  fails $ cabal "check" []
