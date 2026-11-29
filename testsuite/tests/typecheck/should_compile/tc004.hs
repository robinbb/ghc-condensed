module ShouldSucceed where

import Data.Bool (Bool(False, True))

f x = case x of
       True -> True
       False -> x
