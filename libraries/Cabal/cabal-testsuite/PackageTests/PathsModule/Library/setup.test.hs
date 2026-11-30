import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Data.String (fromString)
import GHC.IsList (fromList, fromListN, toList)
import Prelude (fromInteger, fromRational, negate)
import Test.Cabal.Prelude
-- Test that Paths module is generated and available for libraries.
main = setupAndCabalTest $ setup_build []
