-- Test for #2188

module TH_scope where

import Data.Int (Int)

f g = [d| f :: Int
          f = g
          g :: Int
          g = 4 |]
