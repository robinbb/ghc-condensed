-- !!! printing Floats; was a bug in hbc (reported by andy)
--

import Prelude (fromInteger)
import Data.Int (Int)
import System.IO (print)
import Prelude (Float, fromIntegral)
main = print ((fromIntegral (42 :: Int)) :: Float)
