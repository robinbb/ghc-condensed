import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- `cxx-options`, use `extra-libraries` instead of `-l`.
main = cabalTest $
  fails $ cabal "check" []
