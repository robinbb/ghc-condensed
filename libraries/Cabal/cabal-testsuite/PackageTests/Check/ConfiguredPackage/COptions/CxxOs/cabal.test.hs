import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- `cxx-options`, do not use `-O1`.
main = cabalTest $
  cabal "check" []
