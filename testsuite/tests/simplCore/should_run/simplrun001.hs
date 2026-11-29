-- !!! Test filter fusion

-- In GHC 4.06, the filterFB rule was back to front, which
-- made this program hit the "error foo" case instead of
-- working fine.


module Main where

import Data.List (filter, length)
import Data.Maybe (Maybe(Just, Nothing))
import Data.Bool (Bool(False), not)
import Data.Function (const, (.))
import System.IO (IO, print)
import Prelude (error)

main :: IO ()
main = print (length (filter (not . foo)
                             (filter (const False) [Nothing])))
  where foo (Just x) = x
        foo _        = error "foo"
