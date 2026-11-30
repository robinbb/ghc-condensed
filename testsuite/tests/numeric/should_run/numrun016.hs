-- test for trac #8532

import Control.Monad ((>>))
import Prelude (fromInteger, negate)
import Data.Function (($))
import System.IO (IO, print)
import Prelude (Double, Float, Floating(acosh))
import Data.Complex

main :: IO ()
main = do
    print $ acosh ((-1)::Complex Double)
    print $ acosh ((-1)::Complex Float)
