
-- Test for underscores in numeric literals.
-- See #14473
-- This is a testcase for underscores in invalid positions.

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)
import Data.Function ((.))
import System.IO (IO, print)
import Prelude (Num((+)))
main :: IO ()
main = do
    print [
            -- float
            _0.0001,
            0.0001_,

            -- float with exponent
            1e_+23,
            1e+23_,
            1e+_23
          ]
