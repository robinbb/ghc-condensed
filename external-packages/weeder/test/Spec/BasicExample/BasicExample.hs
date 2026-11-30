module Spec.BasicExample.BasicExample where

import Data.Int (Int)
import Prelude (Num(fromInteger, (+)))

unrelated :: Int
unrelated = 3

dependency :: Int
dependency = 1

root :: Int
root = dependency + 1
