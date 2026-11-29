-- See commentary in #17932

module T17932 where

import Data.List (reverse)
import Data.Bool (Bool)
import Data.Int (Int)
import Data.String (String)
import Prelude (seq)

flags (Options f x)
  = reverse (reverse (reverse (reverse (reverse (reverse (reverse (reverse x)))))))
  `seq` f

data X = X String Bool Bool Bool Bool

data Options = Options !X [Int]
