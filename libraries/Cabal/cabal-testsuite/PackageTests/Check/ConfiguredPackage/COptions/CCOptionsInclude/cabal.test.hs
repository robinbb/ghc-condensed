import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- `cc-options`, use `include-dirs` instead of `-I`.
main = cabalTest $
  fails $ cabal "check" []
