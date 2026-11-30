import Prelude  -- prelude-imports: no dump; list the names by hand
import System.Environment
import Test.Hspec

main :: IO ()
main = withProgName "Spec.hs" . hspec $ do
  return ()
