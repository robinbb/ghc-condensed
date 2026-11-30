import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Hspec
import qualified YesodCoreTest

main :: IO ()
main = hspec YesodCoreTest.specs
