import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

-- Please specify `default-language`.
main = cabalTest $
  fails $ cabal "check" []
