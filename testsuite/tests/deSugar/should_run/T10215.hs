import Control.Monad ((>>))
import Prelude (fromInteger, fromRational, negate)
import Data.Bool (Bool, not, (&&))
import Data.Function (($))
import Data.Eq (Eq((==)))
import System.IO (IO, print)
import Prelude (Double, Float, RealFloat(isNegativeZero))
testF :: Float -> Bool
testF x = x == 0 && not (isNegativeZero x)

testD :: Double -> Bool
testD x = x == 0 && not (isNegativeZero x)

main :: IO ()
main = do print $ testF (-0.0)
          print $ testD (-0.0)
