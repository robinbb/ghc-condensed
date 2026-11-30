module T10855 where

import Prelude (fromInteger, negate)

import Data.Bool (Bool(False, True))
import Data.Ord (Ord((>)))
import Data.Int (Int)
import System.IO (print)

bool :: Int
bool = - case 3 > 5 of False -> 0; True -> (-1)
main = print (- do 4)
