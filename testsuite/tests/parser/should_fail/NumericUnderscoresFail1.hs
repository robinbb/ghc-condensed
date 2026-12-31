
-- Test for underscores in numeric literals.
-- See #14473
-- This is a testcase for underscores in invalid positions.

import Prelude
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
