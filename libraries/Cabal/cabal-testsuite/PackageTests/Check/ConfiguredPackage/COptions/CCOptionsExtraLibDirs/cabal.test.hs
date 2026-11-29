import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- `cc-options`, use `extra-lib-dirs` instead of `-L`.
main = cabalTest $
  fails $ cabal "check" []
