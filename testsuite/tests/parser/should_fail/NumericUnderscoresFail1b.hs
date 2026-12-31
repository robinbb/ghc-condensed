
-- Test for underscores in numeric literals.
-- See #14473
-- This is a testcase for underscores in invalid positions.

import Prelude
main :: IO ()
main = do
    print [
            -- float with an underscore against the dot
            0_.0001,
            0._0001
          ]
