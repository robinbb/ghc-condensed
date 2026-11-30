-- Test that floating-point abs works correctly

import Control.Monad ((>>))
import Prelude (fromInteger, negate)
import Data.Function (($))
import System.IO (IO, print)
import Prelude (Double, Float, Floating(sqrt), Fractional((/)), Num(abs))
absF :: Float -> Float
absF = abs

absD :: Double -> Double
absD = abs

main :: IO ()
main = do
    print $ absF (1 / 0)
    print $ absD (1 / 0)
    print $ absF 1
    print $ absD 1
    print $ absF (-1)
    print $ absD (-1)
    print $ absF (-1 / 0)
    print $ absD (-1 / 0)
    print $ absF (0 / 0)
    print $ absD (0 / 0)
    print $ absD $ sqrt (-1)
