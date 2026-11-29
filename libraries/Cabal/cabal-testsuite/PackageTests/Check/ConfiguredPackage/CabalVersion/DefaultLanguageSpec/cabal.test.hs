import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- You need to specify `default-language`.
main = cabalTest $
  fails $ cabal "check" []
