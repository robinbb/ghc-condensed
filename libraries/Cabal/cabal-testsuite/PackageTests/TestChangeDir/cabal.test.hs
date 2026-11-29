import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Cabal.Prelude

main = cabalTest . recordMode DoNotRecord $ do
    -- Building a target that contains whitespace
    cabal "test" ["regression-simple"]
    cabal "bench" ["regression-simple"]
