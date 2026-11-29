import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- `cpp-options`, do not use use non portable flags.
main = cabalTest $
  fails $ cabal "check" []
